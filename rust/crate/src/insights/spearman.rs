//! Spearman ρ, Student-t p değeri ve düzenli tamamlanmamış beta (yalnız std).
//! Dart eşi: `lib/domain/insights/insight_confidence.dart` (aynı algoritma, aynı işlem sırası).

/// Bağlı değerlere ortalama sıra verir (1 tabanlı). Değerler sonlu olmalı; eşitlik `==` ile
/// (-0.0 ve 0.0 bağlıdır).
pub fn average_ranks(values: &[f64]) -> Vec<f64> {
    let mut sorted: Vec<(f64, usize)> = values.iter().copied().zip(0..).collect();
    sorted.sort_unstable_by(|a, b| a.0.total_cmp(&b.0));
    let mut ranks = vec![0.0; values.len()];
    let mut before = 0;
    for group in sorted.chunk_by(|a, b| a.0 == b.0) {
        // Places before+1 ..= before+len share their mean.
        let rank = (2 * before + group.len() + 1) as f64 / 2.0;
        for (_, place) in group {
            if let Some(slot) = ranks.get_mut(*place) {
                *slot = rank;
            }
        }
        before += group.len();
    }
    ranks
}

/// Spearman ρ (ortalama sıralar üzerinde Pearson). n < 2, uzunluk uyumsuz ya da
/// bir serinin sıraları sabitse `None` (tanımsız). Sonuç [-1, 1]'e sıkıştırılır.
pub fn spearman_rho(xs: &[f64], ys: &[f64]) -> Option<f64> {
    let n = xs.len();
    if n != ys.len() || n < 2 {
        return None;
    }
    let rx = average_ranks(xs);
    let ry = average_ranks(ys);
    let nf = n as f64;
    let mut sx = 0.0;
    let mut sy = 0.0;
    for (a, b) in rx.iter().zip(ry.iter()) {
        sx += a;
        sy += b;
    }
    let mx = sx / nf;
    let my = sy / nf;
    let mut cov = 0.0;
    let mut vx = 0.0;
    let mut vy = 0.0;
    for (a, b) in rx.iter().zip(ry.iter()) {
        let dx = a - mx;
        let dy = b - my;
        cov += dx * dy;
        vx += dx * dx;
        vy += dy * dy;
    }
    if vx == 0.0 || vy == 0.0 {
        return None;
    }
    Some((cov / (vx * vy).sqrt()).clamp(-1.0, 1.0))
}

/// Ham değerler üzerinde Pearson r; n < 2, uzunluk uyumsuz ya da bir seri sabitse `None`.
pub fn pearson_r(xs: &[f64], ys: &[f64]) -> Option<f64> {
    let n = xs.len();
    if n != ys.len() || n < 2 {
        return None;
    }
    let nf = n as f64;
    let mut sx = 0.0;
    let mut sy = 0.0;
    for (a, b) in xs.iter().zip(ys.iter()) {
        sx += a;
        sy += b;
    }
    let mx = sx / nf;
    let my = sy / nf;
    let mut cov = 0.0;
    let mut vx = 0.0;
    let mut vy = 0.0;
    for (a, b) in xs.iter().zip(ys.iter()) {
        let dx = a - mx;
        let dy = b - my;
        cov += dx * dy;
        vx += dx * dx;
        vy += dy * dy;
    }
    if vx == 0.0 || vy == 0.0 {
        return None;
    }
    Some((cov / (vx * vy).sqrt()).clamp(-1.0, 1.0))
}

/// ln Γ(z), z ≥ 0.5 (Lanczos, g = 7, 9 katsayı).
fn ln_gamma(z: f64) -> f64 {
    const C: [f64; 9] = [
        0.999_999_999_999_809_9,
        676.520_368_121_885_1,
        -1_259.139_216_722_402_8,
        771.323_428_777_653_1,
        -176.615_029_162_140_6,
        12.507_343_278_686_905,
        -0.138_571_095_265_720_12,
        9.984_369_578_019_572e-6,
        1.505_632_735_149_311_6e-7,
    ];
    let zz = z - 1.0;
    let mut a = C[0];
    let t = zz + 7.5;
    for (i, c) in C.iter().enumerate().skip(1) {
        a += c / (zz + i as f64);
    }
    0.5 * (2.0 * std::f64::consts::PI).ln() + (zz + 0.5) * t.ln() - t + a.ln()
}

/// Sürekli kesir (değiştirilmiş Lentz) — düzenli tamamlanmamış beta için.
fn beta_continued_fraction(x: f64, a: f64, b: f64) -> f64 {
    const MAX_ITER: u32 = 1000;
    // Numerical Recipes betacf ile uyumlu: EPS makine epsilon'u düzeyinde (2,2e-16
    // üstü; 1e-16 altı yalnız del == 1 ile sağlanırdı), TINY 1e-300 (NR FPMIN 1e-30'dan küçük).
    const EPS: f64 = 1e-15;
    const TINY: f64 = 1e-300;
    let qab = a + b;
    let qap = a + 1.0;
    let qam = a - 1.0;
    let mut c = 1.0;
    let mut d = 1.0 - qab * x / qap;
    if d.abs() < TINY {
        d = TINY;
    }
    d = 1.0 / d;
    let mut h = d;
    for m in 1..=MAX_ITER {
        let mf = f64::from(m);
        let m2 = 2.0 * mf;
        let mut aa = mf * (b - mf) * x / ((qam + m2) * (a + m2));
        d = 1.0 + aa * d;
        if d.abs() < TINY {
            d = TINY;
        }
        c = 1.0 + aa / c;
        if c.abs() < TINY {
            c = TINY;
        }
        d = 1.0 / d;
        h *= d * c;
        aa = -(a + mf) * (qab + mf) * x / ((a + m2) * (qap + m2));
        d = 1.0 + aa * d;
        if d.abs() < TINY {
            d = TINY;
        }
        c = 1.0 + aa / c;
        if c.abs() < TINY {
            c = TINY;
        }
        d = 1.0 / d;
        let del = d * c;
        h *= del;
        if (del - 1.0).abs() < EPS {
            break;
        }
    }
    h
}

/// Düzenli tamamlanmamış beta I_x(a, b), a,b > 0.
pub fn regularized_incomplete_beta(x: f64, a: f64, b: f64) -> f64 {
    if x <= 0.0 {
        return 0.0;
    }
    if x >= 1.0 {
        return 1.0;
    }
    let ln_beta = ln_gamma(a + b) - ln_gamma(a) - ln_gamma(b);
    let bt = (ln_beta + a * x.ln() + b * (1.0 - x).ln()).exp();
    if x < (a + 1.0) / (a + b + 2.0) {
        bt * beta_continued_fraction(x, a, b) / a
    } else {
        1.0 - bt * beta_continued_fraction(1.0 - x, b, a) / b
    }
}

/// İki yönlü Student-t p değeri: P(|T| ≥ |t|), df ≥ 1.
pub fn student_t_two_sided_p(t: f64, df: u32) -> f64 {
    let d = f64::from(df);
    let x = d / (d + t * t);
    regularized_incomplete_beta(x, d / 2.0, 0.5).clamp(0.0, 1.0)
}

/// Spearman ρ için iki yönlü p (t yaklaşımı). |ρ| = 1 → 0.
pub fn spearman_p(rho: f64, n: usize) -> f64 {
    if rho.abs() >= 1.0 {
        return 0.0;
    }
    let df = u32::try_from(n.saturating_sub(2)).unwrap_or(u32::MAX);
    let t = rho * (f64::from(df) / (1.0 - rho * rho)).sqrt();
    student_t_two_sided_p(t, df)
}
