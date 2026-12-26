import { Component, OnInit, ChangeDetectorRef, inject } from '@angular/core';
import { Title } from '@angular/platform-browser';
import { CommonModule } from '@angular/common';
import { FormsModule } from '@angular/forms';
import { ActivatedRoute, Router, RouterLink } from '@angular/router';
import { ApiService } from '../../services/api.service';
import { AuthService } from '../../services/auth.service';
import { Team, STAFF_ROLE_LABELS } from '../../models/team.model';
import { RankBadgeComponent } from '../../shared/rank-badge/rank-badge.component';
import { CopyRiotIdComponent } from '../../shared/copy-riot-id/copy-riot-id.component';
import { DialogDirective } from '../../shared/dialog/dialog.directive';
import { LabelPipe } from '../../shared/pipes/label.pipe';

import { ReportButtonComponent } from '../../shared/report-button/report-button.component';
@Component({
  selector: 'app-team-detail',
  standalone: true,
  imports: [CommonModule, FormsModule, RouterLink, RankBadgeComponent, CopyRiotIdComponent, DialogDirective, LabelPipe, ReportButtonComponent],
  templateUrl: './team-detail.component.html',
  styleUrl: './team-detail.component.scss',
})
export class TeamDetailComponent implements OnInit {
  team: Team | null = null;
  /** "Nombre#TAG" de los jugadores, por id de usuario (vacío si no se es jugador del equipo) */
  riotIds: Record<string, string> = {};
  loading = true;
  errorMessage = '';
  actionMessage = '';
  actionError = '';
  actionLoading = false;

  // Delete Team Modal
  showDeleteModal = false;

  // Join Requests
  showJoinModal = false;
  joinRequestMessage = '';
  joinLoading = false;
  joinError = '';
  joinSuccess = '';

  readonly staffLabels = STAFF_ROLE_LABELS;
  private readonly title = inject(Title);

  constructor(
    private readonly route: ActivatedRoute,
    private readonly router: Router,
    private readonly api: ApiService,
    readonly auth: AuthService,
    private readonly cdr: ChangeDetectorRef,
  ) { }

  ngOnInit(): void {
    this.route.params.subscribe((params) => {
      this.loadTeam(params['id']);
    });
  }

  get isOwner(): boolean {
    return !!this.team && this.auth.isAuthenticated() &&
      this.auth.currentUser()?._id === this.team.owner?._id;
  }

  get isPlayerInTeam(): boolean {
    if (!this.team || !this.auth.isAuthenticated()) return false;
    const userId = this.auth.currentUser()?._id;
    const isPlayer = this.team.players?.some((p) => p.user?._id === userId) || false;
    const isStaff = this.team.staff?.some((s) => s.user?._id === userId) || false;
    return isPlayer || isStaff;
  }

  get isPendingRequest(): boolean {
    if (!this.team || !this.auth.isAuthenticated()) return false;
    const userId = this.auth.currentUser()?._id;
    return this.team.joinRequests?.some((r) => r.user?._id === userId && r.status === 'pending') || false;
  }

  get pendingRequests() {
    return this.team?.joinRequests?.filter(r => r.status === 'pending') || [];
  }

  get regionLabel(): string {
    const map: Record<string, string> = { eu: 'Europa', na: 'Norteamérica', ap: 'Asia Pacífico', kr: 'Corea' };
    return map[this.team?.region || ''] || this.team?.region?.toUpperCase() || '—';
  }

  get teamInitials(): string {
    return this.team?.tag?.substring(0, 3) || this.team?.name?.charAt(0) || '?';
  }

  private loadTeam(id: string): void {
    this.loading = true;
    this.errorMessage = '';

    this.api.getTeamById(id).subscribe({
      next: (team) => {
        this.team = team;
        this.loadRiotIds(team.players.map((p) => p.user._id));
        this.title.setTitle(`${team.name} · Equipos · PremadeGG`);
        this.loading = false;
        this.cdr.markForCheck();
      },
      error: () => {
        this.loading = false;
        this.errorMessage = 'No se pudo cargar el equipo';
        this.cdr.markForCheck();
      },
    });
  }

  /** Riot ID enteros de los compañeros: el servidor solo los da a quien ya está dentro */
  private loadRiotIds(userIds: string[]): void {
    this.riotIds = {};
    const me = this.auth.currentUser()?._id;
    if (!me || !userIds.includes(me)) return;
    this.api.getRiotIds(userIds).subscribe({
      next: (ids) => {
        this.riotIds = ids;
        this.cdr.markForCheck();
      },
      // Sin los tags la lista se ve igual, solo con los nombres
      error: () => undefined,
    });
  }

  leaveTeam(): void {
    if (!this.team) return;
    const userId = this.auth.currentUser()?._id;
    if (!userId) return;

    this.actionLoading = true;
    this.actionMessage = '';
    this.actionError = '';

    this.api.removeTeamPlayer(this.team._id, userId).subscribe({
      next: (res) => {
        this.actionMessage = res.message;
        this.actionLoading = false;
        this.loadTeam(this.team!._id);
        this.cdr.markForCheck();
      },
      error: (err) => {
        this.actionError = err.error?.message || 'No se pudo completar la acción. Inténtalo de nuevo.';
        this.actionLoading = false;
        this.cdr.markForCheck();
      },
    });
  }

  removePlayer(userId: string): void {
    if (!this.team) return;
    this.actionLoading = true;
    this.api.removeTeamPlayer(this.team._id, userId).subscribe({
      next: (res) => {
        this.actionMessage = res.message;
        this.actionLoading = false;
        this.loadTeam(this.team!._id);
      },
      error: (err) => {
        this.actionError = err.error?.message || 'No se pudo completar la acción. Inténtalo de nuevo.';
        this.actionLoading = false;
      },
    });
  }

  removeStaff(userId: string): void {
    if (!this.team) return;
    this.actionLoading = true;
    this.api.removeTeamStaff(this.team._id, userId).subscribe({
      next: (res) => {
        this.actionMessage = res.message;
        this.actionLoading = false;
        this.loadTeam(this.team!._id);
      },
      error: (err) => {
        this.actionError = err.error?.message || 'No se pudo completar la acción. Inténtalo de nuevo.';
        this.actionLoading = false;
      },
    });
  }

  removeCoach(): void {
    if (!this.team) return;
    this.actionLoading = true;
    this.api.setTeamCoach(this.team._id, null).subscribe({
      next: () => {
        this.actionMessage = 'Coach removido';
        this.actionLoading = false;
        this.loadTeam(this.team!._id);
      },
      error: (err) => {
        this.actionError = err.error?.message || 'No se pudo completar la acción. Inténtalo de nuevo.';
        this.actionLoading = false;
      },
    });
  }

  openDeleteModal(): void {
    if (!this.team || !this.isOwner) return;
    this.showDeleteModal = true;
    this.actionMessage = '';
    this.actionError = '';
  }

  closeDeleteModal(): void {
    this.showDeleteModal = false;
  }

  deleteTeam(): void {
    if (!this.team || !this.isOwner) return;

    this.actionLoading = true;
    this.actionMessage = '';
    this.actionError = '';

    this.api.deleteTeam(this.team._id).subscribe({
      next: (res) => {
        this.actionMessage = res.message;
        this.actionLoading = false;
        this.cdr.markForCheck();
        // Redirect to teams list after brief delay
        setTimeout(() => this.router.navigate(['/teams']), 1500);
      },
      error: (err) => {
        this.actionError = err.error?.message || 'No se pudo eliminar el equipo. Inténtalo de nuevo.';
        this.actionLoading = false;
        this.cdr.markForCheck();
      }
    });
  }

  goBack(): void {
    this.router.navigate(['/teams']);
  }

  // ── Join Requests ──────────────────────────────────
  openJoinModal(): void {
    this.showJoinModal = true;
    this.joinRequestMessage = '';
    this.joinError = '';
    this.joinSuccess = '';
  }

  closeJoinModal(): void {
    this.showJoinModal = false;
  }

  submitJoinRequest(): void {
    if (!this.team) return;
    this.joinLoading = true;
    this.joinError = '';

    this.api.requestJoinTeam(this.team._id, this.joinRequestMessage.trim()).subscribe({
      next: (res) => {
        this.joinLoading = false;
        this.joinSuccess = res.message;
        this.cdr.markForCheck();
        setTimeout(() => {
          this.closeJoinModal();
          this.loadTeam(this.team!._id);
        }, 1500);
      },
      error: (err) => {
        this.joinLoading = false;
        this.joinError = err.error?.message || 'No se pudo enviar la solicitud. Inténtalo de nuevo.';
        this.cdr.markForCheck();
      }
    });
  }

  reviewJoinRequest(userId: string, status: 'accepted' | 'rejected'): void {
    if (!this.team) return;
    this.actionLoading = true;
    this.actionMessage = '';
    this.actionError = '';

    this.api.reviewJoinRequestTeam(this.team._id, userId, status).subscribe({
      next: (res) => {
        this.actionMessage = res.message;
        this.actionLoading = false;
        this.loadTeam(this.team!._id);
      },
      error: (err) => {
        this.actionError = err.error?.message || 'No se pudo responder a la solicitud. Inténtalo de nuevo.';
        this.actionLoading = false;
        this.cdr.markForCheck();
      }
    });
  }
}
