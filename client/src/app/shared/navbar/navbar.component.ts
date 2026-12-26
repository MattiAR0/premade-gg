import { Component, ElementRef, HostListener, ViewChild } from '@angular/core';
import { RouterLink, RouterLinkActive } from '@angular/router';
import { AuthService } from '../../services/auth.service';
import { NotificationBellComponent } from '../notification-bell/notification-bell.component';
import { MessagePanelComponent } from '../message-panel/message-panel.component';

@Component({
  selector: 'app-navbar',
  standalone: true,
  imports: [RouterLink, RouterLinkActive, NotificationBellComponent, MessagePanelComponent],
  templateUrl: './navbar.component.html',
  styleUrl: './navbar.component.scss',
})
export class NavbarComponent {
  menuOpen = false;
  userMenuOpen = false;

  @ViewChild('menuToggle') private menuToggle?: ElementRef<HTMLButtonElement>;
  @ViewChild('userButton') private userButton?: ElementRef<HTMLButtonElement>;

  constructor(readonly authService: AuthService) { }

  /** Esc cierra el menú abierto y devuelve el foco al botón que lo abrió */
  @HostListener('document:keydown.escape')
  onEscape(): void {
    if (this.userMenuOpen) {
      this.closeUserMenu();
      this.userButton?.nativeElement.focus();
    } else if (this.menuOpen) {
      this.closeMenu();
      this.menuToggle?.nativeElement.focus();
    }
  }

  toggleMenu(): void {
    this.menuOpen = !this.menuOpen;
    document.body.style.overflow = this.menuOpen ? 'hidden' : '';
  }

  closeMenu(): void {
    this.menuOpen = false;
    document.body.style.overflow = '';
  }

  toggleUserMenu(): void {
    this.userMenuOpen = !this.userMenuOpen;
  }

  closeUserMenu(): void {
    this.userMenuOpen = false;
  }

  logout(): void {
    this.closeMenu();
    this.closeUserMenu();
    this.authService.logout();
  }

  /** Obtiene la primera letra del Riot ID o email para el avatar placeholder */
  getInitial(): string {
    const user = this.authService.currentUser();
    if (!user) return '?';
    return user.riotId?.charAt(0)?.toUpperCase() || user.email?.charAt(0)?.toUpperCase() || '?';
  }

  /** Imagen de perfil actual; null si no tiene */
  get avatarUrl(): string | null {
    return this.authService.currentUser()?.profileImage ?? null;
  }
}
