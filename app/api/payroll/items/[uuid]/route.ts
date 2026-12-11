import { NextResponse } from 'next/server';

import { withRole } from '@/lib/auth';
import { markItemPaid, markItemUnpaid } from '@/lib/payroll';

export const runtime = 'nodejs';

// Marca (o desmarca) un item de liquidacion como pagado (admin). El pago real
// (transferencia) es externo; aca se registra. Body opcional {paid:boolean}:
// sin body o {paid:true} => marca pagado (idempotente); {paid:false} => deshace.
export const PUT = withRole(
  'administrator',
  async (request, _user, context) => {
    const { uuid } = await context.params;
    let paid = true;
    try {
      const body = await request.json();
      if (body && typeof body.paid === 'boolean') paid = body.paid;
    } catch {
      // sin body => marcar pagado (compatibilidad con el panel actual)
    }
    const item = paid ? await markItemPaid(uuid) : await markItemUnpaid(uuid);
    if (!item) {
      return NextResponse.json({ error: 'Item no encontrado.' }, { status: 404 });
    }
    return NextResponse.json({ item });
  },
);
