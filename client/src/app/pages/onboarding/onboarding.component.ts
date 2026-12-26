import { Component, ChangeDetectorRef, OnInit } from '@angular/core';
import { FormsModule } from '@angular/forms';
import { ActivatedRoute, Router } from '@angular/router';
import { AuthService } from '../../services/auth.service';
import { LabelPipe } from '../../shared/pipes/label.pipe';
import { VALORANT_RANKS } from '../../models/user.model';
import { riotIdError } from '../../shared/riot-id';

/**
 * Riot ID y rango que declara el jugador. Obligatorio para quien entra con Google/Discord
 * o no terminó el registro: sin rango ni rol no puede usar el LFG.
 */
@Component({
  selector: 'app-onboarding',
  standalone: true,
  imports: [FormsModule, LabelPipe],
  templateUrl: './onboarding.component.html',
  styleUrl: '../register/register.component.scss',
})
export class OnboardingComponent implements OnInit {
  gameName = '';
  tagLine = '';
  region = 'eu';
  rank = '';
  role = '';
  schedule = '';

  errorMessage = '';
  loading = false;

  readonly regions = [
    { value: 'eu', label: 'Europa' },
    { value: 'na', label: 'Norteamérica' },
    { value: 'ap', label: 'Asia Pacífico' },
    { value: 'kr', label: 'Corea' },
  ];

  readonly ranks = VALORANT_RANKS;
  readonly roles = ['Duelist', 'Controller', 'Initiator', 'Sentinel', 'Flex'];
  readonly schedules = ['Weekends', 'Evenings', 'Late Night', 'Mornings', 'Flexible'];

  constructor(
    private readonly authService: AuthService,
    private readonly router: Router,
    private readonly route: ActivatedRoute,
    private readonly cdr: ChangeDetectorRef,
  ) {}

  /** Ruta interna a la que volver (solo rutas relativas, evita open redirects) */
  private get returnUrl(): string {
    const url = this.route.snapshot.queryParamMap.get('returnUrl') || '/';
    return url.startsWith('/') && !url.startsWith('//') && !url.startsWith('/onboarding') ? url : '/';
  }

  /** Rellena el formulario con lo que el usuario escribió al registrarse */
  async ngOnInit(): Promise<void> {
    const pending = await this.authService.getPendingOnboardingData();
    if (pending.riotId?.includes('#')) {
      const idx = pending.riotId.lastIndexOf('#');
      this.gameName = pending.riotId.slice(0, idx);
      this.tagLine = pending.riotId.slice(idx + 1);
    }
    this.region = pending.region || this.region;
    this.rank = pending.rank || '';
    this.role = pending.role || '';
    this.schedule = pending.schedule || '';
    this.cdr.markForCheck();
  }

  /** Casilla de términos, privacidad y edad mínima */
  acceptTerms = false;
  termsError = false;

  /** Muestra el error y lo pone a la vista: el aviso está arriba del formulario y el botón, abajo */
  private fail(message: string): void {
    this.loading = false;
    this.errorMessage = message;
    this.cdr.markForCheck();
    setTimeout(() => document.querySelector('.c-auth-card__error')?.scrollIntoView({ block: 'center' }));
  }

  onSubmit(): void {
    this.errorMessage = '';
    if (!this.acceptTerms) {
      this.termsError = true;
      return this.fail('Para usar PremadeGG tienes que aceptar los términos de uso y tener 16 años o más.');
    }
    this.termsError = false;

    const riotError = riotIdError(this.gameName, this.tagLine);
    if (riotError) return this.fail(riotError);
    if (!this.rank || !this.role || !this.schedule) {
      return this.fail('Selecciona tu rango, tu rol y tu horario de juego');
    }

    this.loading = true;
    this.authService
      .completeOnboarding({
        riotId: `${this.gameName.trim()}#${this.tagLine.trim()}`,
        region: this.region,
        rank: this.rank,
        role: this.role,
        schedule: this.schedule,
        acceptTerms: this.acceptTerms,
      })
      .subscribe({
        next: () => this.router.navigateByUrl(this.returnUrl),
        error: (err) => this.fail(err.error?.message || 'No se pudo guardar tu Riot ID. Inténtalo de nuevo.'),
      });
  }

  logout(): void {
    this.authService.logout();
  }
}
