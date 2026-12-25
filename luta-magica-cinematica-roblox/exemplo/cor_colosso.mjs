// ============================================================================
//  cor_colosso.mjs — Colosso (titã de pedra), S=1.8, yaw base 180 (frente +Z)
//  rootFwd + → +Z (para frente); groundEnv 1 = pés no chão (autoUp)
//  Convenção de pitch: + = inclina para TRÁS / olha para CIMA; − = para FRENTE / olha para BAIXO
// ============================================================================
export const COLOSSO_BASE = [1.4, 0, -4.6];
export const COLOSSO_DEF = {
  rootSide: 0, rootUp: 0.3, rootFwd: 0, rootPitch: 0, rootYaw: 0, rootRoll: 0, groundEnv: 1,
  torsoPitch: -6, torsoYaw: 0, torsoRoll: 0,
  headPitch: 0, headYaw: 0, headRoll: 0,
  armRSwing: 6, armRYaw: 0, armRRaise: 18, elbowR: 26,
  armLSwing: 6, armLYaw: 0, armLRaise: 18, elbowL: 26,
  legRSwing: 4, legRRaise: 7, kneeR: 10,
  legLSwing: -4, legLRaise: 7, kneeL: 10,
  magia: 0.08, lifeAmp: 1.5,
};

export const COLOSSO_FRAMES = [
  // ---------- standoff (respiração pesada) ----------
  [0.0, {}, 'io'],
  [1.0, { torsoPitch: -9, headPitch: 2, magia: 0.12, armRRaise: 20, armLRaise: 20, torsoRoll: 2 }, 'io'],
  [1.8, { torsoPitch: -5, headPitch: 5, torsoYaw: -5, headYaw: 4, magia: 0.15, armRRaise: 18, armLRaise: 18, torsoRoll: -1 }, 'io'],
  [2.2, { torsoPitch: -7, headPitch: 1, torsoYaw: 0, headYaw: 0, armRRaise: 22, armLSwing: 10, torsoRoll: 0 }, 'io'],
  // ---------- 3 orbes (flinch crescente: cabeça → tronco → braços) ----------
  [2.62, { headPitch: 18, headYaw: 6, torsoPitch: -2, torsoYaw: -5, torsoRoll: 2, magia: 0.2, armRRaise: 26, armLRaise: 24 }, 'out'],
  [2.72, { headPitch: 6, headYaw: 2, torsoPitch: -5, torsoYaw: -2, torsoRoll: 0 }, 'io'],
  [2.77, { headPitch: 26, headYaw: -8, torsoPitch: 5, torsoYaw: 8, torsoRoll: 4, rootFwd: -0.22, magia: 0.28, armRRaise: 32, armLSwing: 14, elbowL: 36 }, 'out'],
  [2.87, { headPitch: 8, headYaw: -2, torsoPitch: -4, torsoYaw: 3, torsoRoll: 1, rootFwd: -0.3 }, 'io'],
  [2.92, { headPitch: 32, headYaw: 10, torsoPitch: 12, torsoYaw: -14, torsoRoll: -6, rootFwd: -0.58, rootSide: 0.18, magia: 0.34, armRSwing: -16, armRRaise: 36, elbowR: 40, armLSwing: 20, armLRaise: 30, elbowL: 48, legRSwing: -14, kneeR: 20, legLSwing: 12, kneeL: 32 }, 'outq'],
  [3.04, { headPitch: 6, headYaw: 4, torsoPitch: -4, torsoYaw: -6, torsoRoll: -2, rootFwd: -0.8, rootSide: 0.1, armRSwing: -6, armRRaise: 30, elbowR: 34, armLSwing: 12, armLRaise: 26, elbowL: 38, legRSwing: -18, kneeR: 16, legLSwing: 18, kneeL: 36 }, 'io'],
  [3.16, { headPitch: 2, headYaw: 0, torsoPitch: -8, torsoYaw: 0, torsoRoll: 0, rootFwd: -1.0, rootSide: 0, armRSwing: 2, armRRaise: 24, elbowR: 28, armLSwing: 4, armLRaise: 24, elbowL: 28, legRSwing: -10, kneeR: 14, legLSwing: -8, kneeL: 16, magia: 0.3 }, 'io'],
  // ---------- rugido ----------
  [3.56, { torsoPitch: -26, torsoYaw: -6, headPitch: -14, headYaw: 0, rootFwd: -1.08, armRSwing: -28, armRRaise: 36, elbowR: 62, armRYaw: -10, armLSwing: -28, armLRaise: 36, elbowL: 62, armLYaw: -10, legRSwing: -6, kneeR: 44, legLSwing: 0, kneeL: 40, magia: 0.42, torsoRoll: 3 }, 'in'],
  [3.66, { torsoPitch: 20, torsoYaw: 0, headPitch: 38, rootFwd: -0.92, armRSwing: -32, armRRaise: 74, elbowR: 16, armRYaw: 0, armLSwing: -32, armLRaise: 74, elbowL: 16, armLYaw: 0, legRSwing: -8, kneeR: 16, legLSwing: 10, kneeL: 20, magia: 0.96, torsoRoll: 0 }, 'outq'],
  [3.76, { torsoPitch: 16, torsoRoll: -3, headPitch: 34, headRoll: 3, rootFwd: -0.9, magia: 0.9, armRRaise: 76, armLRaise: 76 }, 'lin'],
  [3.86, { torsoPitch: 22, torsoRoll: 3, headPitch: 40, headRoll: -3, rootFwd: -0.94, magia: 0.96, armRRaise: 78, armLRaise: 78 }, 'lin'],
  [3.96, { torsoPitch: 17, torsoRoll: -2, headPitch: 35, headRoll: 2, rootFwd: -0.9, magia: 0.9, armRRaise: 72, armLRaise: 72 }, 'lin'],
  [4.06, { torsoPitch: 19, torsoRoll: 1, headPitch: 36, headRoll: 0, rootFwd: -0.92, magia: 0.86 }, 'lin'],
  [4.2, { torsoPitch: -5, torsoYaw: 0, torsoRoll: 0, headPitch: 2, headRoll: 0, armRSwing: 2, armRRaise: 26, elbowR: 30, armLSwing: 2, armLRaise: 26, elbowL: 30, legRSwing: 2, kneeR: 14, legLSwing: -4, kneeL: 14, magia: 0.55, rootFwd: -0.9 }, 'io'],
  // ---------- agacha e salta ----------
  [4.46, { torsoPitch: -38, torsoYaw: 0, headPitch: 16, rootFwd: -0.55, armRSwing: -44, armRRaise: 32, elbowR: 50, armLSwing: -44, armLRaise: 32, elbowL: 50, legRSwing: 48, legRRaise: 12, kneeR: 92, legLSwing: 44, legLRaise: 12, kneeL: 88, magia: 0.6, rootSide: 0.15 }, 'in'],
  [4.52, { groundEnv: 0 }, 'hold'],
  [4.52, { torsoPitch: -8, headPitch: 10, rootFwd: 0.9, armRSwing: 150, armRRaise: 14, elbowR: 52, armLSwing: 150, armLRaise: 14, elbowL: 52, legRSwing: 4, legRRaise: 8, kneeR: 6, legLSwing: -2, legLRaise: 8, kneeL: 6, magia: 0.8, rootSide: 0, rootUp: 0.3, rootPitch: -8 }, 'out'],
  [4.58, { rootUp: 2.7, rootPitch: -10, torsoPitch: -2, rootFwd: 2.6, magia: 0.9 }, 'out'],
  [4.68, { rootUp: 4.5, rootPitch: -4, rootFwd: 5.1, legRSwing: 28, kneeR: 60, legLSwing: 20, kneeL: 70, armRSwing: 156, elbowR: 58, armLSwing: 156, elbowL: 58 }, 'out'],
  [4.8, { rootUp: 3.4, rootPitch: -14, torsoPitch: -22, rootFwd: 7.8, legRSwing: 36, kneeR: 74, legLSwing: 22, kneeL: 64, headPitch: 12, magia: 0.95 }, 'in'],
  [4.88, { rootUp: 1.0, rootPitch: -18, torsoPitch: -38, rootFwd: 9.05, legRSwing: 46, kneeR: 88, legLSwing: 36, kneeL: 80, armRSwing: 70, armRRaise: 10, elbowR: 14, armLSwing: 70, armLRaise: 10, elbowL: 14, headPitch: 8 }, 'in'],
  // ---------- esmagamento (4 mãos no chão) ----------
  [4.90, { groundEnv: 0 }, 'hold'],
  [4.92, { groundEnv: 1, rootPitch: 0, rootSide: 0, torsoPitch: -74, torsoYaw: 0, torsoRoll: 0, headPitch: -16, headYaw: -6, rootFwd: 9.14, legRSwing: 72, legRRaise: 18, kneeR: 142, legLSwing: 64, legLRaise: 18, kneeL: 134, armRSwing: 90, armRYaw: 0, armRRaise: 8, elbowR: 4, armLSwing: 90, armLYaw: 0, armLRaise: 8, elbowL: 4, magia: 1.0 }, 'outq'],
  [5.0, { torsoPitch: -68, torsoRoll: 0, headPitch: -10, magia: 0.8, rootFwd: 9.16 }, 'out'],
  [5.08, { torsoPitch: -70, headPitch: -6, armRSwing: 86, armLSwing: 86 }, 'io'],
  // ---------- levanta e cruza os braços ----------
  [5.2, { torsoPitch: -48, torsoYaw: 8, headPitch: 0, legRSwing: 58, kneeR: 122, legLSwing: 48, kneeL: 112, armRSwing: 80, armRRaise: 14, elbowR: 56, armRYaw: 22, armLSwing: 80, armLRaise: 14, elbowL: 56, armLYaw: 22, magia: 0.65, rootFwd: 9.12, rootSide: -0.1 }, 'io'],
  [5.36, { torsoPitch: -16, torsoYaw: 0, headPitch: 0, legRSwing: -16, legRRaise: 9, kneeR: 26, legLSwing: 24, legLRaise: 9, kneeL: 40, armRSwing: 74, armRRaise: 5, elbowR: 98, armRYaw: 36, armLSwing: 74, armLRaise: 5, elbowL: 98, armLYaw: 36, magia: 0.72, rootFwd: 9.1, rootSide: 0 }, 'io'],
  [5.46, { torsoPitch: -10, headPitch: -6, legRSwing: -19, kneeR: 22, legLSwing: 27, kneeL: 46, armRSwing: 74, armRRaise: 2, elbowR: 104, armLSwing: 74, armLRaise: 2, elbowL: 104, magia: 0.8 }, 'out'],
  // ---------- empurrado pelo feixe ----------
  [5.5, { torsoPitch: 8, headPitch: 4, rootFwd: 8.86, torsoYaw: 4, magia: 0.86, armRSwing: 66, armLSwing: 66 }, 'outq'],
  [5.58, { torsoPitch: -16, headPitch: -14, rootFwd: 7.4, torsoYaw: 8, torsoRoll: 4, legRSwing: -25, legLSwing: 34, kneeL: 52, magia: 0.85 }, 'out'],
  [5.7, { rootFwd: 5.0, torsoRoll: -4, torsoYaw: 4, torsoPitch: -14, legRSwing: -28, legLSwing: 38, kneeL: 56, kneeR: 20 }, 'lin'],
  [5.82, { rootFwd: 2.6, torsoRoll: 4, torsoYaw: 8, torsoPitch: -18, legRSwing: -30, legLSwing: 42, kneeL: 60, headPitch: -16 }, 'lin'],
  [5.94, { rootFwd: 0.2, torsoRoll: -4, torsoYaw: 5, torsoPitch: -15, legRSwing: -26, legLSwing: 40, kneeL: 58 }, 'lin'],
  [6.04, { rootFwd: -2.0, torsoRoll: 0, torsoYaw: 14, torsoPitch: -12, legRSwing: -22, legLSwing: 36, kneeL: 60, headPitch: -14, magia: 0.9 }, 'lin'],
  // ---------- explode e cai de joelhos ----------
  [6.1, { rootFwd: -2.3, torsoPitch: -34, torsoYaw: 18, torsoRoll: -8, headPitch: -26, headYaw: -10, legRSwing: 48, legRRaise: 14, kneeR: 118, legLSwing: 36, legLRaise: 12, kneeL: 112, armRSwing: 30, armRRaise: 32, elbowR: 70, armRYaw: 0, armLSwing: 38, armLRaise: 36, elbowL: 84, armLYaw: 0, magia: 0.3 }, 'outq'],
  [6.26, { rootFwd: -2.34, torsoPitch: -38, torsoYaw: 14, torsoRoll: -4, headPitch: -32, headYaw: -4, legRSwing: 50, kneeR: 122, legLSwing: 38, kneeL: 116, armRSwing: 26, armRRaise: 28, elbowR: 64, armLSwing: 34, armLRaise: 32, elbowL: 78, magia: 0.22 }, 'out'],
  // ---------- arranca pedregulho e arremessa ----------
  [6.36, { torsoPitch: -46, torsoYaw: 22, torsoRoll: 2, headPitch: 14, headYaw: -12, armRSwing: 64, armRRaise: 4, elbowR: 18, armRYaw: 6, armLSwing: 44, armLRaise: 24, elbowL: 60, rootFwd: -2.12, magia: 0.35 }, 'out'],
  [6.4, { armRSwing: 70, elbowR: 12, torsoPitch: -42, rootFwd: -2.06, magia: 0.42 }, 'out'],
  [6.46, { torsoPitch: 14, torsoYaw: -30, torsoRoll: -4, headPitch: 4, headYaw: 8, armRSwing: 156, armRRaise: 26, elbowR: 84, armRYaw: -12, armLSwing: 26, armLRaise: 18, elbowL: 40, legRSwing: 36, kneeR: 82, legLSwing: 34, kneeL: 74, rootFwd: -2.2, magia: 0.45 }, 'in'],
  [6.52, { torsoPitch: -28, torsoYaw: 34, torsoRoll: 4, headPitch: -6, headYaw: -8, armRSwing: 96, armRRaise: 8, elbowR: 8, armRYaw: 14, armLSwing: -18, armLRaise: 30, elbowL: 46, legRSwing: 44, kneeR: 62, legLSwing: 8, kneeL: 32, rootFwd: -1.55, magia: 0.5 }, 'outq'],
  [6.66, { torsoPitch: -34, torsoYaw: 30, armRSwing: 74, elbowR: 22, rootFwd: -1.42, legRSwing: 42, kneeR: 58, magia: 0.4 }, 'out'],
  [6.9, { torsoPitch: -20, torsoYaw: 14, torsoRoll: 0, headPitch: 4, headYaw: -4, armRSwing: 36, armRRaise: 22, elbowR: 42, armRYaw: 0, armLSwing: 6, armLRaise: 22, elbowL: 36, legRSwing: 24, kneeR: 44, legLSwing: 20, kneeL: 40, rootFwd: -1.5, magia: 0.3 }, 'io'],
  // ---------- vê o pilar cair e ruge (fúria) ----------
  [7.1, { torsoPitch: -14, torsoYaw: 8, headPitch: 6, headYaw: -16, headRoll: -4, armRSwing: 20, armRRaise: 20, elbowR: 32, magia: 0.25, torsoRoll: 2 }, 'io'],
  [7.24, { torsoYaw: 18, headYaw: 22, headPitch: 4, torsoPitch: -10, torsoRoll: -2, armRRaise: 24, armLRaise: 22 }, 'out'],
  [7.34, { torsoYaw: 16, headYaw: 20, headPitch: 6 }, 'io'],
  [7.64, { torsoPitch: -36, torsoYaw: 0, torsoRoll: 0, headPitch: -14, headYaw: 0, headRoll: 0, armRSwing: -44, armRRaise: 38, elbowR: 66, armLSwing: -44, armLRaise: 38, elbowL: 66, legRSwing: 46, legRRaise: 12, kneeR: 90, legLSwing: 42, legLRaise: 12, kneeL: 86, rootFwd: -1.95, rootSide: -0.12, magia: 0.7, rootYaw: 0 }, 'in'],
  [7.78, { torsoPitch: 16, torsoYaw: -4, headPitch: 20, legRSwing: 40, kneeR: 78, legLSwing: 36, kneeL: 74, armRSwing: -30, armRRaise: 44, elbowR: 50, armLSwing: -30, armLRaise: 44, elbowL: 50, magia: 0.9, rootFwd: -1.9 }, 'outq'],
  // ---------- salto 2 (no ar, interceptado pela NOVA) ----------
  [7.88, { groundEnv: 0 }, 'hold'],
  [7.88, { rootUp: 0.32, rootPitch: -6, torsoPitch: -4, headPitch: 12, rootFwd: -1.75, armRSwing: 160, armRRaise: 14, elbowR: 52, armLSwing: 160, armLRaise: 14, elbowL: 52, legRSwing: 4, legRRaise: 8, kneeR: 6, legLSwing: -2, legLRaise: 8, kneeL: 6, magia: 0.98, rootSide: 0 }, 'out'],
  [7.96, { rootUp: 2.6, rootFwd: 0.5, torsoPitch: -2, rootPitch: -8, legRSwing: 26, kneeR: 56, legLSwing: 18, kneeL: 64, elbowR: 58, elbowL: 58, armRSwing: 164, armLSwing: 164, headPitch: 8 }, 'out'],
  [8.1, { rootUp: 5.5, rootFwd: 3.8, torsoPitch: -12, rootPitch: 4, legRSwing: 40, kneeR: 78, legLSwing: 26, kneeL: 70, armRSwing: 158, elbowR: 46, armLSwing: 158, elbowL: 46, headPitch: 12, torsoYaw: 6, magia: 1.05 }, 'out'],
  [8.28, { rootUp: 4.9, rootFwd: 7.0, torsoPitch: -24, rootPitch: 12, legRSwing: 44, kneeR: 80, legLSwing: 30, kneeL: 72, armRSwing: 150, elbowR: 38, armLSwing: 150, elbowL: 38, headPitch: 8, torsoYaw: 10, magia: 1.08 }, 'in'],
  [8.42, { rootUp: 3.7, rootFwd: 8.9, torsoPitch: -28, rootPitch: 14, legRSwing: 40, kneeR: 74, legLSwing: 24, kneeL: 66, armRSwing: 142, armRRaise: 10, elbowR: 34, armLSwing: 144, armLRaise: 10, elbowL: 34, headPitch: 6, torsoYaw: 12, rootYaw: 0, torsoRoll: 0 }, 'lin'],
  // ---------- atingido pela NOVA: voa e cai de costas ----------
  [8.47, { rootUp: 4.9, rootFwd: 8.15, rootPitch: 26, rootYaw: 0, rootRoll: 0, torsoPitch: 32, torsoYaw: 20, torsoRoll: -14, headPitch: 34, headYaw: -18, headRoll: 12, armRSwing: 44, armRRaise: 88, elbowR: 22, armLSwing: 86, armLRaise: 24, elbowL: 98, armRYaw: 0, armLYaw: 0, legRSwing: 46, legRRaise: 18, kneeR: 78, legLSwing: -18, legLRaise: 14, kneeL: 46, magia: 0.9 }, 'outq'],
  [8.6, { rootUp: 6.0, rootFwd: 7.0, rootPitch: 12, rootYaw: 8, rootRoll: 4, torsoPitch: 22, torsoYaw: 14, torsoRoll: -8, headPitch: 24, headYaw: -12, headRoll: 6, armRSwing: 50, armRRaise: 80, elbowR: 30, armLSwing: 78, armLRaise: 34, elbowL: 86, legRSwing: 40, kneeR: 70, legLSwing: -8, kneeL: 40, magia: 0.6 }, 'out'],
  [8.82, { rootUp: 1.6, rootFwd: 4.7, rootPitch: 46, rootYaw: 8, rootRoll: 3, torsoPitch: 8, torsoYaw: 10, torsoRoll: -4, headPitch: 8, headYaw: -8, headRoll: 4, armRSwing: 34, armRRaise: 80, elbowR: 32, armLSwing: 50, armLRaise: 46, elbowL: 60, legRSwing: 36, kneeR: 62, legLSwing: 4, kneeL: 44, magia: 0.3 }, 'in'],
  [9.06, { rootUp: -3.82, rootFwd: 1.95, rootPitch: 86, rootYaw: 0, rootRoll: 0, torsoPitch: 2, torsoYaw: 0, torsoRoll: 0, headPitch: 4, headYaw: -8, headRoll: 6, armRSwing: 6, armRRaise: 70, elbowR: 22, armRYaw: 0, armLSwing: -4, armLRaise: 72, elbowL: 26, armLYaw: 0, legRSwing: 26, legRRaise: 16, kneeR: 48, legLSwing: 6, legLRaise: 18, kneeL: 30, magia: 0.08, lifeAmp: 0.5 }, 'outq'],
  [9.14, { rootUp: -3.66, rootPitch: 81, rootFwd: 1.92, headPitch: 0, torsoPitch: -2, armRSwing: 10, armLSwing: 0, legRSwing: 30, kneeR: 54 }, 'out'],
  [9.24, { rootUp: -3.86, rootPitch: 86, rootFwd: 1.9, headPitch: 5, torsoPitch: 2, armRSwing: 5, armLSwing: -4, legRSwing: 25, kneeR: 47 }, 'io'],
  // ---------- relâmpagos (convulsões) ----------
  [9.37, { rootUp: -3.74, rootPitch: 84, torsoPitch: -10, torsoRoll: 7, headPitch: -8, armRRaise: 84, armRSwing: 24, elbowR: 14, legRSwing: 44, kneeR: 84, legLSwing: 14, kneeL: 48, magia: 0.4 }, 'outq'],
  [9.47, { rootUp: -3.86, rootPitch: 86, torsoPitch: 2, torsoRoll: 0, headPitch: 5, armRRaise: 70, armRSwing: 5, elbowR: 22, legRSwing: 25, kneeR: 47, legLSwing: 6, kneeL: 30, magia: 0.15 }, 'out'],
  [9.57, { rootUp: -3.72, rootPitch: 84, torsoPitch: -8, torsoRoll: -7, headPitch: -6, armRRaise: 70, armRSwing: 4, elbowR: 26, armLSwing: 20, armLRaise: 86, elbowL: 12, legRSwing: 12, kneeR: 32, legLSwing: 18, kneeL: 54, magia: 0.45 }, 'outq'],
  [9.67, { rootUp: -3.86, rootPitch: 86, torsoPitch: 2, torsoRoll: 0, headPitch: 5, armRRaise: 70, armRSwing: 5, elbowR: 22, armLSwing: -4, armLRaise: 72, elbowL: 26, legRSwing: 25, kneeR: 47, legLSwing: 6, kneeL: 30, magia: 0.15 }, 'out'],
  [9.77, { rootUp: -3.68, rootPitch: 83, torsoPitch: -14, torsoRoll: 9, headPitch: -12, armRRaise: 86, armRSwing: 28, elbowR: 12, armLSwing: 24, armLRaise: 84, elbowL: 10, legRSwing: 48, kneeR: 94, legLSwing: 18, kneeL: 58, legRRaise: 22, legLRaise: 22, magia: 0.5 }, 'outq'],
  [9.88, { rootUp: -3.87, rootPitch: 86, torsoPitch: 2, torsoRoll: 0, headPitch: 5, armRRaise: 70, armRSwing: 5, elbowR: 22, armLSwing: -4, armLRaise: 72, elbowL: 26, legRSwing: 25, kneeR: 47, legLSwing: 6, kneeL: 30, legRRaise: 16, legLRaise: 18, magia: 0.12 }, 'out'],
  // ---------- JULGAMENTO ----------
  [10.05, { rootUp: -3.5, rootPitch: 80, rootFwd: 1.86, torsoPitch: -10, torsoYaw: -4, torsoRoll: 6, headPitch: -16, headYaw: -6, armRSwing: 34, armRRaise: 82, elbowR: 16, armLSwing: 46, armLRaise: 40, elbowL: 62, legRSwing: 48, kneeR: 90, legLSwing: 8, kneeL: 50, legRRaise: 20, legLRaise: 18, magia: 0.55 }, 'outq'],
  [10.2, { rootUp: -3.6, rootPitch: 83, torsoPitch: -2, torsoYaw: -2, torsoRoll: 2, headPitch: -2, headYaw: -6, armRSwing: 24, armRRaise: 76, elbowR: 22, armLSwing: 26, armLRaise: 56, elbowL: 42, legRSwing: 38, kneeR: 74, legLSwing: 8, kneeL: 42, magia: 0.25 }, 'out'],
  [10.55, { rootUp: -3.86, rootPitch: 86, torsoPitch: 2, torsoYaw: 0, torsoRoll: 0, headPitch: 5, headYaw: -8, armRSwing: 6, armRRaise: 70, elbowR: 22, armLSwing: -4, armLRaise: 72, elbowL: 26, legRSwing: 25, kneeR: 47, legLSwing: 6, kneeL: 30, legRRaise: 16, legLRaise: 18, magia: 0.06 }, 'out'],
  [11.3, { armRSwing: 3, armRRaise: 72, elbowR: 28, armLSwing: -6, elbowL: 30, headPitch: 7, rootUp: -3.88 }, 'io'],
  [12.4, { armRSwing: 1, armRRaise: 74, elbowR: 32, lifeAmp: 0.25 }, 'io'],
];
