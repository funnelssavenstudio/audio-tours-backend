-- Migracion 004: evitar quincenas de liquidacion solapadas.
-- Dos periodos que se pisan harian que un mismo evento (por su fecha) se cuente
-- en ambos => doble pago al guia. Este constraint lo impide a nivel DB (incluso
-- ante inserciones por API directa). Usa el gist de rangos (no requiere btree_gist
-- porque solo se excluye por solapamiento de daterange, sin igualdad escalar).
-- Idempotente.

DO $$
BEGIN
  IF NOT EXISTS (
    SELECT 1 FROM pg_constraint WHERE conname = 'payroll_period_no_overlap'
  ) THEN
    ALTER TABLE ext.payroll_period
      ADD CONSTRAINT payroll_period_no_overlap
      EXCLUDE USING gist (daterange(start_date, end_date, '[]') WITH &&);
  END IF;
END $$;
