import { Component, ChangeDetectorRef } from '@angular/core';
import { FormsModule } from '@angular/forms';
import { ActivatedRoute, Router, RouterLink } from '@angular/router';
import { AuthService } from '../../services/auth.service';
import { OauthButtonsComponent } from '../../shared/oauth-buttons/oauth-buttons.component';
import { LabelPipe } from '../../shared/pipes/label.pipe';
import { VALORANT_RANKS } from '../../models/user.model';
import { riotIdError } from '../../shared/riot-id';

@Component({
  selector: 'app-register',
  standalone: true,
  imports: [FormsModule, RouterLink, OauthButtonsComponent, LabelPipe],
  templateUrl: './register.component.html',
  styleUrl: './register.component.scss',
})
export class RegisterComponent {
  // Form fields
  email = '';
  password = '';
  confirmPassword = '';
  gameName = '';
  tagLine = '';
  region = 'eu';
  rank = '';
  role = '';
  // Por defecto: se cambia después en el perfil (un campo menos en el registro)
  schedule = 'Flexible';

  // General state
  errorMessage = '';
  loading = false;
  /** El proyecto exige confirmar el email: se muestra el aviso en lugar del formulario */
  confirmationSent = false;

  readonly regions = [
    { value: 'eu', label: 'Europa' },
    { value: 'na', label: 'Norteamérica' },
    { value: 'ap', label: 'Asia Pacífico' },
    { value: 'kr', label: 'Corea' },
  ];

  readonly ranks = VALORANT_RANKS;
  readonly roles = ['Duelist', 'Controller', 'Initiator', 'Sentinel', 'Flex'];

  constructor(
    private readonly authService: AuthService,
    private readonly router: Router,
    private readonly route: ActivatedRoute,
    private readonly cdr: ChangeDetectorRef,
  ) { }

  /** Ruta interna a la que volver tras registrarse (solo rutas relativas, evita open redirects) */
  private get returnUrl(): string {
    const url = this.route.snapshot.queryParamMap.get('returnUrl') || '/';
    return url.startsWith('/') && !url.startsWith('//') ? url : '/';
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

    // Validaciones
    if (!this.email || !this.password || !this.confirmPassword) {
      return this.fail('Rellena todos los campos del formulario.');
    }

    if (this.password.length < 6) {
      return this.fail('La contraseña debe tener al menos 6 caracteres');
    }

    if (this.password !== this.confirmPassword) {
      return this.fail('Las contraseñas no coinciden');
    }

    const riotError = riotIdError(this.gameName, this.tagLine);
    if (riotError) return this.fail(riotError);

    if (!this.rank) {
      return this.fail('Selecciona tu rango actual');
    }

    if (!this.role) {
      return this.fail('Selecciona tu rol principal');
    }

    if (!this.acceptTerms) {
      this.termsError = true;
      return this.fail('Para crear la cuenta tienes que aceptar los términos de uso y tener 16 años o más.');
    }
    this.termsError = false;

    this.loading = true;

    this.authService.register({
      email: this.email,
      password: this.password,
      riotId: `${this.gameName.trim()}#${this.tagLine.trim()}`,
      region: this.region,
      rank: this.rank,
      role: this.role,
      schedule: this.schedule,
      acceptTerms: this.acceptTerms,
    }).subscribe({
      next: (res) => {
        if (res.emailConfirmationRequired) {
          this.loading = false;
          this.confirmationSent = true;
          this.cdr.markForCheck();
          return;
        }
        this.router.navigateByUrl(this.returnUrl);
      },
      error: (err) => {
        // Cuenta creada pero no se pudo guardar el Riot ID: se termina en /onboarding
        if (err.onboardingRequired) {
          this.router.navigate(['/onboarding'], { queryParams: { returnUrl: this.returnUrl } });
          return;
        }
        this.fail(err.error?.message || 'No se pudo crear la cuenta. Inténtalo de nuevo.');
      },
    });
  }
}
