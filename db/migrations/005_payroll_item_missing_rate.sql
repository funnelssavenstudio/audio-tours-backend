-- Marca los items de liquidacion de un guia que tiene tours en el periodo pero
-- NO tenia tarifa vigente (monto = 0). Sirve para que el panel lo avise y no se
-- pague de menos en silencio. Idempotente.
ALTER TABLE ext.payroll_item
  ADD COLUMN IF NOT EXISTS missing_rate boolean NOT NULL DEFAULT false;
