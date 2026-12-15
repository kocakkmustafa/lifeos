//! Benjamini–Hochberg FDR (monoton düzeltme, q ≤ 1).

/// Girdi sırasıyla BH q değerleri. Eşit p'ler aynı q'yu alır.
pub fn benjamini_hochberg(p_values: &[f64]) -> Vec<f64> {
    let m = p_values.len();
    let mut order: Vec<(usize, f64)> = p_values.iter().copied().enumerate().collect();
    order.sort_by(|a, b| a.1.total_cmp(&b.1).then(a.0.cmp(&b.0)));
    let mut running = 1.0_f64;
    let mut sorted_q: Vec<(usize, f64)> = Vec::with_capacity(m);
    for (rank0, (idx, p)) in order.iter().enumerate().rev() {
        let adj = p * m as f64 / (rank0 + 1) as f64;
        if adj < running {
            running = adj;
        }
        sorted_q.push((*idx, running));
    }
    let mut out = vec![0.0; m];
    for (idx, q) in sorted_q {
        if let Some(slot) = out.get_mut(idx) {
            *slot = q;
        }
    }
    out
}
