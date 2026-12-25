// ============================================================================
//  cor_cam.mjs — câmera cinematográfica (14 planos) + shakes + warps (hitstop/slow-mo)
//  k(t, tx,ty,tz, az, el, dist, fov, ease) — ângulos em graus; posição orbital:
//  pos = alvo + (sin(az)*cos(el), sin(el), cos(az)*cos(el)) * dist
// ============================================================================
const k = (t, tx, ty, tz, az, el, dist, fov, ease) => ({ t, tx, ty, tz, az, el, dist, fov, ease: ease || 'io' });

export const CAM = [
  // S1 — establishing wide push-in (3/4 sudeste, lente 54: mostra o mosaico, o anel de pilares e as ruínas iluminadas)
  k(0.0, 0.0, 6.6, -1.5, 30, 10, 30, 54),
  k(2.1, 0.0, 5.7, 0.4, 7, 8, 22, 58),
  // S2 — 3/4 lateral (orbes / escudo): nunca atrás da Rubra
  k(2.1, 0.2, 6.0, 0.4, 46, 9, 13.8, 56),
  k(2.62, 0.3, 6.1, -0.6, 48, 9, 12.6, 55),
  k(3.05, 0.3, 6.3, -1.2, 49, 9, 12.0, 54),
  k(3.62, 0.2, 6.4, -1.0, 47, 8, 12.6, 55),
  // S3 — low angle no Colosso rugindo
  k(3.62, 1.2, 8.4, -5.2, 26, -15, 12.0, 68),
  k(4.02, 1.2, 8.8, -5.2, 33, -11, 14.2, 71, 'out'),
  k(4.16, 1.2, 8.2, -5.2, 35, -10, 14.6, 69),
  // S4 — wide 3/4 frontal (salto + esmagamento) — sem cruzar os pilares
  k(4.16, 0.4, 5.6, 0.4, 40, 10, 26, 60),
  k(4.5, 0.6, 5.0, 1.8, 36, 8, 24.5, 62),
  k(4.88, 0.8, 3.8, 4.6, 32, 5, 22, 66, 'in'),
  k(4.96, 0.8, 2.9, 4.7, 30, 4, 19.5, 71, 'outq'),
  // S5 — 3/4 frontal da Rubra carregando (Colosso erguendo ao fundo à esquerda)
  k(4.96, -1.4, 8.0, 8.5, 112, 6, 12.8, 54),
  k(5.2, -1.5, 8.1, 8.45, 104, 5, 11.9, 52),
  k(5.46, -1.5, 8.1, 8.4, 98, 4, 11.0, 50),
  // S6 — wide lateral sudoeste (feixe) — corredor livre entre Pilar3 (-16,8) e o centro
  k(5.46, 0.0, 7.6, 1.6, -45, 7, 27, 60),
  k(5.76, 0.0, 7.4, 0.4, -43, 6, 27, 60, 'lin'),
  k(6.06, 0.0, 7.0, -1.6, -40, 5, 26, 62, 'lin'),
  // S7 — médio do Colosso ajoelhado (Rubra ao fundo à direita)
  k(6.06, 0.3, 6.4, -4.8, 132, 14, 14.5, 52),
  k(6.58, 0.4, 6.2, -4.6, 128, 13, 12.5, 50),
  // S8 — tracking da pedra até a Rubra (lado sudoeste livre)
  k(6.58, 0.0, 7.0, -4.6, -40, 8, 24, 58),
  k(6.72, 0.0, 7.2, -2.2, -39, 8, 23, 58, 'lin'),
  k(6.84, 0.0, 7.0, 2.4, -38, 8, 21, 60, 'lin'),
  k(7.1, 0.0, 6.8, 5.2, -37, 8, 20, 62, 'out'),
  // S9 — pilar destruído (enquadramento centralizado no Pilar4)
  k(7.1, 16.0, 8.2, 8.0, 24, 7, 22, 62),
  k(7.28, 16.0, 8.6, 8.0, 26, 6, 24, 66, 'out'),
  k(7.62, 15.2, 7.4, 8.4, 30, 6, 24, 64),
  // S10 — wide baixo: salto 2, NOVA e queda do Colosso
  k(7.62, 0.6, 7.0, -1.0, -30, 5, 29, 58),
  k(7.95, 0.5, 8.0, 0.8, -27, 4, 27.5, 60),
  k(8.42, 0.4, 9.6, 3.4, -22, 3, 24.5, 63, 'out'),
  k(8.62, 0.6, 9.4, 3.4, -20, 4, 23, 64),
  k(8.88, 0.8, 7.2, 1.0, -18, 5, 22, 63, 'in'),
  k(9.1, 1.0, 3.8, -2.4, -16, 6, 21, 62, 'out'),
  // S11 — low angle na Rubra contra o eclipse, pan desce para o julgamento
  k(9.1, -1.8, 9.4, 5.2, 12, -8, 20, 56),
  k(9.36, -1.7, 11.6, 6.0, 14, -17, 16.5, 54),
  k(9.86, -1.6, 11.9, 6.0, 10, -19, 15.0, 52),
  k(10.04, -0.2, 7.6, 1.5, 4, -4, 21, 58, 'in'),
  // S12 — wide do JULGAMENTO
  k(10.04, 0.8, 4.8, -2.0, 22, 9, 29, 68),
  k(10.3, 0.8, 5.2, -2.2, 23, 11, 30.5, 66, 'out'),
  k(10.62, 0.4, 5.6, -3.0, 26, 12, 31, 64),
  // S13 — wide da torre desabando
  k(10.62, -4.0, 9.0, -12.0, 28, 9, 36, 60),
  k(11.05, -7.0, 7.0, -8.0, 32, 9, 34, 62, 'in'),
  k(11.45, -8.5, 5.2, -5.0, 36, 8, 31, 62, 'out'),
  // S14 — outro: órbita + push-in na pose de vitória
  k(11.45, -1.8, 6.0, 5.0, 24, 11, 24, 60),
  k(12.45, -1.8, 6.3, 5.3, 2, 6, 13.2, 54),
  k(14.95, -1.8, 6.4, 5.3, -20, 4, 11.0, 52),
];

// cortes = primeiro quadro de cada plano (quadros com mesmo t)
export const CUTS = [0.0, 2.1, 3.62, 4.16, 4.96, 5.46, 6.06, 6.58, 7.1, 7.62, 9.1, 10.04, 10.62, 11.45];

// shakes: {t, dur, amp (studs), roll (graus), fov (graus, negativo = punch-in)}
export const WSC = [
  { t: 2.6, dur: 0.1, amp: 0.06, roll: 0.2, fov: 0 },
  { t: 2.75, dur: 0.1, amp: 0.08, roll: 0.3, fov: 0 },
  { t: 2.9, dur: 0.18, amp: 0.16, roll: 0.6, fov: -1 },
  { t: 3.66, dur: 0.5, amp: 0.16, roll: 0.9, fov: 0 },
  { t: 3.74, dur: 0.22, amp: 0.18, roll: 0.8, fov: -1 },
  { t: 4.92, dur: 0.45, amp: 0.85, roll: 2.6, fov: -4.5 },
  { t: 5.46, dur: 0.16, amp: 0.12, roll: 0.4, fov: -1 },
  { t: 6.04, dur: 0.28, amp: 0.42, roll: 1.4, fov: -2.5 },
  { t: 6.52, dur: 0.12, amp: 0.08, roll: 0.2, fov: 0 },
  { t: 6.82, dur: 0.14, amp: 0.14, roll: 0.6, fov: -1 },
  { t: 7.15, dur: 0.4, amp: 0.7, roll: 2.2, fov: -3.5 },
  { t: 7.44, dur: 0.3, amp: 0.16, roll: 0.6, fov: 0 },
  { t: 7.88, dur: 0.22, amp: 0.26, roll: 1.0, fov: -1.5 },
  { t: 8.42, dur: 0.6, amp: 1.25, roll: 3.4, fov: -6.5 },
  { t: 9.06, dur: 0.45, amp: 0.8, roll: 2.2, fov: -3 },
  { t: 9.35, dur: 0.2, amp: 0.14, roll: 0.5, fov: 0 },
  { t: 9.56, dur: 0.2, amp: 0.14, roll: 0.5, fov: 0 },
  { t: 9.76, dur: 0.2, amp: 0.14, roll: 0.5, fov: 0 },
  { t: 10.02, dur: 0.75, amp: 1.7, roll: 3.8, fov: -7.5 },
  { t: 10.45, dur: 0.95, amp: 0.45, roll: 1.3, fov: -1 },
  { t: 11.3, dur: 0.35, amp: 0.2, roll: 0.6, fov: 0 },
];

// hitstop/slow-mo: {t, fre (s reais congelado), slow:[durReal, vel], pos: posição no eixo tAnim}
export const WARPS = [
  { t: 2.6, fre: 0.035 },
  { t: 2.75, fre: 0.035 },
  { t: 2.9, fre: 0.09 },
  { t: 3.66, fre: 0.05 },
  { t: 4.92, fre: 0.11 },
  { t: 5.46, fre: 0.03 },
  { t: 6.04, fre: 0.07 },
  { t: 6.52, fre: 0.03 },
  { t: 6.82, fre: 0.045 },
  { t: 7.15, fre: 0.085 },
  { t: 8.42, fre: 0.13, slow: [0.42, 0.30] },
  { t: 9.06, fre: 0.10 },
  { t: 9.35, fre: 0.03 },
  { t: 9.56, fre: 0.03 },
  { t: 9.76, fre: 0.03 },
  { t: 10.02, fre: 0.15, slow: [0.55, 0.28] },
  { t: 10.45, fre: 0.06 },
  { t: 11.45, fre: 0.04 },
];
