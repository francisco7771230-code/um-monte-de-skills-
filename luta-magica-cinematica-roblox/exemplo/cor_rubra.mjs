// ============================================================================
//  cor_rubra.mjs — Rubra (feiticeira flutuante), S=0.95, yaw base 0 (frente -Z)
//  Frames: [t, overrides, easeDeChegada]
//  Convenção de pitch: + = inclina para TRÁS / olha para CIMA; − = para FRENTE / olha para BAIXO
//  torsoYaw + = ombro direito à frente; arm swing + = braço para frente; raise + = abre para o lado
// ============================================================================
export const RUBRA_BASE = [-1.8, 0, 3.6];
export const RUBRA_DEF = {
  rootSide: 0, rootUp: 2.45, rootFwd: 0, rootPitch: 0, rootYaw: 0, rootRoll: 0, groundEnv: 0,
  torsoPitch: 3, torsoYaw: 0, torsoRoll: 0,
  headPitch: -3, headYaw: 0, headRoll: 0,
  armRSwing: 10, armRYaw: 6, armRRaise: 16, elbowR: 26,
  armLSwing: 10, armLYaw: 6, armLRaise: 16, elbowL: 26,
  legRSwing: 20, legRRaise: 6, kneeR: 52,
  legLSwing: 2, legLRaise: 8, kneeL: 30,
  magia: 0.2, lifeAmp: 1,
};

export const RUBRA_FRAMES = [
  // ---------- standoff ----------
  [0.0, {}, 'io'],
  [0.9, { rootUp: 2.55, torsoPitch: 5, headPitch: -5, armRRaise: 19, armLRaise: 19, magia: 0.24, torsoYaw: -3 }, 'io'],
  [1.55, { rootUp: 2.45, torsoPitch: 2, headPitch: -1, magia: 0.3, torsoYaw: -6, headYaw: 4 }, 'io'],
  [1.85, { rootUp: 2.5, torsoPitch: 4, headPitch: -2, torsoYaw: -2, headYaw: 2 }, 'io'],
  // ---------- rajada de 3 orbes ----------
  [2.06, { torsoYaw: -14, torsoPitch: 6, headPitch: -3, headYaw: 0, armRSwing: -6, armRRaise: 24, elbowR: 56, armRYaw: -4, armLSwing: 14, armLRaise: 18, elbowL: 30, magia: 0.5, rootFwd: 0.25, legRSwing: 16, kneeR: 46 }, 'in'],
  [2.30, { torsoYaw: 28, torsoPitch: -10, headPitch: -4, headYaw: -6, armRSwing: 98, armRRaise: 6, armRYaw: 14, elbowR: 6, armLSwing: -22, armLRaise: 28, armLYaw: -10, elbowL: 46, magia: 0.95, rootFwd: 0.55, legRSwing: 14, kneeR: 40, legLSwing: -8, kneeL: 22 }, 'out'],
  [2.37, { torsoYaw: 32, torsoPitch: -13, armRSwing: 103, elbowR: 3, magia: 0.85, rootFwd: 0.45 }, 'out'],
  [2.45, { torsoYaw: 27, torsoPitch: -8, armRSwing: 95, elbowR: 9, magia: 0.92, rootFwd: 0.58 }, 'io'],
  [2.52, { torsoYaw: 32, torsoPitch: -13, armRSwing: 102, elbowR: 4, magia: 0.85, rootFwd: 0.48 }, 'out'],
  [2.60, { torsoYaw: 27, torsoPitch: -8, armRSwing: 95, elbowR: 9, magia: 0.95, rootFwd: 0.6 }, 'io'],
  [2.67, { torsoYaw: 33, torsoPitch: -14, armRSwing: 104, elbowR: 2, magia: 0.85, rootFwd: 0.48 }, 'out'],
  [2.86, { torsoYaw: 25, torsoPitch: -6, armRSwing: 92, elbowR: 14, magia: 0.7, rootFwd: 0.55 }, 'io'],
  // ---------- rugido / escudo ----------
  [3.40, { torsoYaw: 24, torsoPitch: 2, headPitch: 0, headYaw: 0, armRSwing: 88, elbowR: 22, armLSwing: -10, armLRaise: 34, elbowL: 60, magia: 0.6, rootUp: 2.5 }, 'io'],
  [3.58, { torsoYaw: -14, torsoPitch: -6, headPitch: -4, headYaw: 8, armRSwing: 26, armRRaise: 22, elbowR: 64, armRYaw: 0, armLSwing: 82, armLRaise: 10, armLYaw: 16, elbowL: 94, magia: 1.05, rootUp: 2.3, rootFwd: 0.35, legRSwing: 26, kneeR: 62, legLSwing: 6, kneeL: 46 }, 'out'],
  [3.66, { torsoPitch: 10, torsoYaw: -18, armLSwing: 88, elbowL: 86, rootFwd: 0.05, magia: 1.1, rootUp: 2.2 }, 'outq'],
  [3.82, { torsoPitch: -4, torsoYaw: -12, armLSwing: 74, elbowL: 98, rootFwd: 0.25, magia: 0.85, rootUp: 2.32 }, 'io'],
  [4.04, { torsoYaw: 4, torsoPitch: 2, headPitch: -6, headYaw: 0, armRSwing: 30, armRRaise: 24, elbowR: 52, armRYaw: 4, armLSwing: 40, armLRaise: 22, elbowL: 66, armLYaw: 4, magia: 0.6, rootUp: 2.45, rootFwd: 0.2, legRSwing: 20, kneeR: 52, legLSwing: 2, kneeL: 30 }, 'io'],
  // ---------- teleporte (fuga do esmagamento) ----------
  [4.16, { torsoPitch: -14, headPitch: -12, torsoYaw: 0, rootUp: 2.3, armRSwing: 44, elbowR: 84, armRRaise: 14, armRYaw: 0, armLSwing: 44, elbowL: 84, armLRaise: 14, armLYaw: 0, legRSwing: 30, kneeR: 72, legLSwing: 16, kneeL: 56, magia: 0.85, rootFwd: 0.2 }, 'in'],
  [4.29, { torsoPitch: -22, rootUp: 1.75, armRSwing: 56, elbowR: 108, armLSwing: 56, elbowL: 108, legRSwing: 44, kneeR: 96, legLSwing: 30, kneeL: 82, magia: 1.15, rootFwd: 0.1 }, 'in'],
  [4.3, { rootFwd: -5.4, rootUp: 4.8, torsoPitch: 8, headPitch: -4, armRSwing: 18, armRRaise: 46, elbowR: 16, armLSwing: 18, armLRaise: 46, elbowL: 16, legRSwing: -12, kneeR: 22, legLSwing: 16, kneeL: 38, magia: 0.9 }, 'hold'],
  [4.38, { rootUp: 4.6, torsoPitch: 5, armRSwing: 24, armRRaise: 40, elbowR: 24, armLSwing: 24, armLRaise: 40, elbowL: 24, magia: 0.8 }, 'out'],
  // ---------- carga do feixe ----------
  [4.86, { torsoYaw: 0, torsoPitch: 8, headPitch: -8, armRSwing: 46, armRRaise: 34, elbowR: 80, armRYaw: 8, armLSwing: 46, armLRaise: 34, elbowL: 80, armLYaw: 8, legRSwing: 24, kneeR: 56, legLSwing: 6, kneeL: 38, magia: 0.92, rootFwd: -5.05, rootUp: 4.42, rootSide: -0.15 }, 'io'],
  [5.06, { torsoPitch: 12, torsoYaw: -6, armRSwing: 30, armRRaise: 38, elbowR: 104, armRYaw: 22, armLSwing: 30, armLRaise: 38, elbowL: 104, armLYaw: 22, legRSwing: 28, kneeR: 64, legLSwing: 10, kneeL: 48, magia: 1.15, rootUp: 4.3, rootFwd: -5.0, headPitch: -10 }, 'io'],
  [5.18, { torsoRoll: -3, torsoYaw: 4, elbowR: 98, elbowL: 110, magia: 1.2, rootUp: 4.36, headPitch: -8 }, 'io'],
  [5.28, { torsoRoll: 3, torsoYaw: -8, elbowR: 110, elbowL: 98, magia: 1.24, rootUp: 4.28, headPitch: -10 }, 'io'],
  [5.38, { torsoRoll: -2, torsoYaw: 0, elbowR: 102, elbowL: 102, magia: 1.3, rootUp: 4.38, headPitch: -8, armRSwing: 34, armLSwing: 34 }, 'io'],
  [5.46, { torsoPitch: -6, torsoYaw: 0, torsoRoll: 0, headPitch: -4, armRSwing: 92, armRRaise: 10, armRYaw: 16, elbowR: 8, armLSwing: 92, armLRaise: 10, armLYaw: 16, elbowL: 8, magia: 1.45, rootUp: 4.26, rootFwd: -4.95, legRSwing: 10, kneeR: 38, legLSwing: 34, kneeL: 74, rootRoll: 0 }, 'out'],
  // ---------- feixe (pulsos) ----------
  [5.56, { torsoPitch: -10, armRSwing: 96, armLSwing: 96, elbowR: 5, elbowL: 5, rootFwd: -4.85, rootUp: 4.2, magia: 1.5, torsoRoll: 2, rootRoll: 1.5 }, 'out'],
  [5.68, { torsoPitch: -6, armRSwing: 92, armLSwing: 92, elbowR: 9, elbowL: 9, rootFwd: -4.95, rootUp: 4.28, magia: 1.42, torsoRoll: -2, rootRoll: -1.5 }, 'io'],
  [5.80, { torsoPitch: -10, armRSwing: 95, armLSwing: 95, elbowR: 6, elbowL: 6, rootFwd: -5.0, rootUp: 4.2, magia: 1.5, torsoRoll: 2, rootRoll: 1.5, legRSwing: 6, legLSwing: 38 }, 'io'],
  [5.92, { torsoPitch: -7, armRSwing: 93, armLSwing: 93, elbowR: 8, elbowL: 8, rootFwd: -5.05, rootUp: 4.26, magia: 1.45, torsoRoll: -2, rootRoll: -1.5 }, 'io'],
  [6.04, { torsoPitch: -14, armRSwing: 99, armLSwing: 99, elbowR: 2, elbowL: 2, rootFwd: -5.08, rootUp: 4.2, magia: 1.55, torsoRoll: 0, rootRoll: 0 }, 'out'],
  // ---------- pós-feixe ----------
  [6.20, { torsoPitch: 8, torsoYaw: 0, armRSwing: 74, elbowR: 30, armLSwing: 76, elbowL: 28, magia: 0.8, rootUp: 4.02, rootFwd: -4.9, headPitch: -10, headYaw: 0, legRSwing: 20, kneeR: 52, legLSwing: 8, kneeL: 36 }, 'out'],
  [6.44, { torsoPitch: 3, armRSwing: 34, armRRaise: 22, elbowR: 44, armLSwing: 32, armLRaise: 22, elbowL: 44, magia: 0.55, rootUp: 3.9, rootFwd: -4.8, headPitch: -12, headYaw: 4 }, 'io'],
  // ---------- rebate a pedra ----------
  [6.64, { torsoYaw: 18, torsoPitch: 8, headYaw: -2, armRSwing: 34, armRRaise: 58, elbowR: 100, armRYaw: -18, armLSwing: 24, armLRaise: 30, elbowL: 60, magia: 0.75, rootFwd: -4.72, rootUp: 3.95, legRSwing: 24, kneeR: 58 }, 'in'],
  [6.82, { torsoYaw: -26, torsoPitch: -10, armRSwing: 86, armRRaise: 18, elbowR: 16, armRYaw: 44, armLSwing: -14, armLRaise: 38, elbowL: 52, magia: 1.05, rootFwd: -4.42, rootUp: 3.86, legRSwing: 10, kneeR: 42, legLSwing: 26, kneeL: 62, rootRoll: -4, headYaw: 6 }, 'out'],
  [6.92, { torsoYaw: -32, torsoPitch: -12, armRSwing: 98, armRRaise: 14, elbowR: 10, armRYaw: 52, rootFwd: -4.46, rootRoll: -6, magia: 0.9 }, 'out'],
  [7.10, { torsoYaw: -8, torsoPitch: 2, torsoRoll: 0, armRSwing: 44, armRRaise: 26, elbowR: 42, armRYaw: 10, armLSwing: 24, armLRaise: 24, elbowL: 40, magia: 0.6, rootFwd: -4.6, rootUp: 3.9, headPitch: -6, headYaw: 12, rootRoll: 0, legRSwing: 20, kneeR: 52, legLSwing: 4, kneeL: 34 }, 'io'],
  // ---------- sobe e prepara a NOVA ----------
  [7.45, { torsoYaw: -4, headYaw: 6, headPitch: -4, armRSwing: 28, armRRaise: 30, elbowR: 50, armLSwing: 24, armLRaise: 28, elbowL: 46, magia: 0.7, rootUp: 4.35, rootFwd: -4.62 }, 'io'],
  [7.72, { torsoPitch: 8, torsoYaw: 0, headPitch: -14, headYaw: -4, armRSwing: 110, armRRaise: 22, elbowR: 88, armRYaw: 0, armLSwing: 110, armLRaise: 22, elbowL: 88, armLYaw: 0, magia: 1.05, rootUp: 5.5, rootFwd: -4.1, legRSwing: 14, kneeR: 44, legLSwing: -6, kneeL: 26 }, 'io'],
  [8.02, { torsoPitch: 12, armRSwing: 164, armRRaise: 10, elbowR: 66, armLSwing: 164, armLRaise: 10, elbowL: 66, magia: 1.3, rootUp: 6.55, rootFwd: -3.1, headPitch: -16, legRSwing: 6, kneeR: 30, legLSwing: -4, kneeL: 22 }, 'out'],
  [8.18, { elbowR: 58, elbowL: 58, magia: 1.4, rootUp: 6.9, rootFwd: -2.7, armRSwing: 168, armLSwing: 168, torsoRoll: -4, headPitch: -18 }, 'io'],
  [8.28, { elbowR: 46, elbowL: 46, magia: 1.52, rootUp: 7.12, rootFwd: -2.38, armRSwing: 171, armLSwing: 171, torsoRoll: 4, headPitch: -16 }, 'io'],
  [8.36, { elbowR: 40, elbowL: 40, magia: 1.62, rootUp: 7.24, rootFwd: -2.22, armRSwing: 173, armLSwing: 173, torsoRoll: 0, headPitch: -14, torsoPitch: 14 }, 'in'],
  [8.42, { torsoPitch: -24, torsoYaw: 0, headPitch: 2, armRSwing: 100, armRRaise: 16, elbowR: 4, armLSwing: 100, armLRaise: 16, elbowL: 4, magia: 1.75, rootUp: 6.7, rootFwd: -2.05, legRSwing: -10, kneeR: 18, legLSwing: 12, kneeL: 30 }, 'outq'],
  [8.62, { torsoPitch: -14, armRSwing: 70, armRRaise: 26, elbowR: 14, armLSwing: 70, armLRaise: 26, elbowL: 14, magia: 1.3, rootUp: 6.45, rootFwd: -2.2, headPitch: -10, torsoYaw: -6, legRSwing: 0, kneeR: 26, legLSwing: 8, kneeL: 28 }, 'out'],
  [8.90, { torsoPitch: -5, torsoYaw: 0, armRSwing: 40, armRRaise: 34, elbowR: 34, armLSwing: 40, armLRaise: 34, elbowL: 34, magia: 1.0, rootUp: 6.3, rootFwd: -2.42, headPitch: -18, legRSwing: 14, kneeR: 40, legLSwing: 2, kneeL: 28 }, 'io'],
  [9.12, { torsoPitch: 4, torsoYaw: -8, armRSwing: 34, armRRaise: 30, elbowR: 40, armLSwing: 36, armLRaise: 30, elbowL: 42, magia: 1.05, rootUp: 6.42, rootFwd: -2.55, headPitch: -12, legRSwing: 20, kneeR: 50 }, 'io'],
  // ---------- sobe e chama os 3 relâmpagos ----------
  [9.34, { rootUp: 7.55, rootFwd: -2.86, rootSide: -0.3, rootYaw: 0, torsoPitch: 8, torsoYaw: 10, headPitch: -8, headYaw: -6, armRSwing: 168, armRRaise: 8, elbowR: 18, armRYaw: 0, armLSwing: 58, armLRaise: 16, elbowL: 16, armLYaw: 8, magia: 1.35, legRSwing: 16, kneeR: 40, legLSwing: -2, kneeL: 20 }, 'in'],
  [9.38, { armLSwing: 72, elbowL: 4, torsoPitch: 10, torsoYaw: 14, headPitch: -8, magia: 1.5, rootRoll: 4 }, 'out'],
  [9.50, { armLSwing: 56, elbowL: 18, torsoPitch: 7, torsoYaw: 8, magia: 1.35, rootRoll: -2, rootUp: 7.8 }, 'io'],
  [9.58, { armLSwing: 70, elbowL: 6, torsoPitch: 10, torsoYaw: 12, headPitch: -9, magia: 1.5, rootRoll: 5, rootUp: 7.92 }, 'out'],
  [9.70, { armLSwing: 56, elbowL: 18, torsoPitch: 7, torsoYaw: 8, magia: 1.38, rootRoll: -2, rootUp: 8.02 }, 'io'],
  [9.78, { armLSwing: 74, elbowL: 4, torsoPitch: 11, torsoYaw: 14, headPitch: -10, magia: 1.55, rootRoll: 4, rootUp: 8.12 }, 'out'],
  [9.86, { armLSwing: 60, elbowL: 12, torsoPitch: 10, torsoYaw: 6, magia: 1.48, rootRoll: 0, rootUp: 8.2, armRSwing: 170, elbowR: 14 }, 'io'],
  // ---------- JULGAMENTO ----------
  [9.965, { torsoPitch: 16, torsoYaw: 0, headPitch: -4, headYaw: 0, armRSwing: 172, armRRaise: 6, elbowR: 10, armLSwing: 170, armLRaise: 6, elbowL: 10, armLYaw: 0, magia: 1.62, rootUp: 8.34, rootFwd: -3.0, legRSwing: 6, kneeR: 16, legLSwing: 6, kneeL: 16, torsoRoll: 0 }, 'in'],
  [10.02, { torsoPitch: -28, torsoYaw: 0, headPitch: -6, armRSwing: 66, armRRaise: 12, elbowR: 8, armLSwing: 68, armLRaise: 12, elbowL: 8, magia: 1.8, rootUp: 7.5, rootFwd: -2.72, legRSwing: -8, kneeR: 24, legLSwing: 14, kneeL: 30 }, 'outq'],
  [10.16, { torsoPitch: -22, armRSwing: 56, elbowR: 18, armLSwing: 58, elbowL: 18, magia: 1.45, rootUp: 7.35, headPitch: -12 }, 'out'],
  [10.42, { torsoPitch: -10, armRSwing: 40, armRRaise: 22, elbowR: 34, armLSwing: 42, armLRaise: 22, elbowL: 34, magia: 1.15, rootUp: 7.0, rootFwd: -2.5, headPitch: -14, torsoYaw: 4, headYaw: 10 }, 'io'],
  [10.70, { torsoPitch: 0, torsoYaw: 0, headPitch: -10, headYaw: 14, armRSwing: 24, armRRaise: 28, elbowR: 38, armLSwing: 22, armLRaise: 26, elbowL: 40, magia: 0.85, rootUp: 6.2, rootFwd: -2.32, legRSwing: 20, kneeR: 52, legLSwing: 2, kneeL: 30 }, 'io'],
  // ---------- gira, desce e pose de vitória ----------
  [11.02, { rootYaw: 52, rootUp: 5.1, rootFwd: -2.2, rootSide: 0.1, torsoYaw: -8, headYaw: 0, headPitch: -6, armRSwing: 22, armRRaise: 34, elbowR: 44, armLSwing: 18, armLRaise: 30, elbowL: 48, magia: 0.75 }, 'io'],
  [11.36, { rootYaw: 112, rootUp: 3.7, torsoYaw: -10, torsoPitch: 2, headPitch: -2, headYaw: 6, armRSwing: 46, armRRaise: 36, elbowR: 70, armLSwing: 10, armLRaise: 38, elbowL: 78, armLYaw: 16, magia: 0.8, legRSwing: 26, kneeR: 62, legLSwing: 0, legLRaise: 12, kneeL: 34 }, 'io'],
  [11.62, { rootYaw: 150, rootUp: 1.92, torsoYaw: -6, torsoPitch: -6, headPitch: -4, headYaw: 8, armRSwing: 150, armRRaise: 20, elbowR: 22, armLSwing: -12, armLRaise: 36, elbowL: 104, armLYaw: 22, magia: 1.05, rootFwd: -2.04, rootSide: 0, legRSwing: 30, kneeR: 70, legLSwing: -6, kneeL: 26, legLRaise: 10, torsoRoll: -4 }, 'out'],
  [11.78, { rootUp: 2.42, torsoPitch: 4, torsoYaw: -10, torsoRoll: 4, armRSwing: 168, armRRaise: 26, elbowR: 24, magia: 1.12, legRSwing: 26, kneeR: 58, legLSwing: 2, kneeL: 28 }, 'out'],
  [11.98, { rootUp: 2.24, torsoPitch: 1, torsoYaw: -8, torsoRoll: 2, headPitch: 0, headYaw: 6, armRSwing: 162, armRRaise: 24, elbowR: 34, armRYaw: 6, armLSwing: -14, armLRaise: 34, elbowL: 108, armLYaw: 24, magia: 0.95, legRSwing: 22, kneeR: 54, legLSwing: -2, kneeL: 26, legRRaise: 6 }, 'io'],
  [12.5, { rootUp: 2.3, torsoPitch: 2, torsoYaw: -7, headYaw: 8, headRoll: -3, magia: 0.88, elbowR: 31, armRRaise: 27 }, 'io'],
  [13.2, { rootUp: 2.4, torsoPitch: 3, torsoYaw: -9, headYaw: 4, magia: 0.95, elbowR: 35, armRRaise: 22 }, 'io'],
  [14.0, { rootUp: 2.32, torsoPitch: 2, torsoYaw: -8, headYaw: 6, magia: 0.88, elbowR: 32, armRRaise: 25 }, 'io'],
  [14.6, { rootUp: 2.38, torsoPitch: 3, torsoYaw: -9, headYaw: 5, magia: 0.92, elbowR: 34, armRRaise: 23 }, 'io'],
];
