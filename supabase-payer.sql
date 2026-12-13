-- وِكاد — اسم صاحب الحساب المحوَّل منه + تاريخ السداد الكامل
-- الصقه كاملاً في Supabase ← SQL Editor ← New query ← Run. آمن للتشغيل أكثر من مرة.
alter table public.orders add column if not exists deposit        numeric(10,2);
alter table public.orders add column if not exists deposit_date   date;
-- طريقة الدفع المفضلة: كانت في supabase-payment-method.sql ولم تُشغَّل
alter table public.orders add column if not exists payment_method text;
alter table public.orders add column if not exists payer_name     text;
alter table public.orders add column if not exists paid_full_date date;

comment on column public.orders.payer_name     is 'اسم صاحب الحساب البنكي المحوَّل منه';
comment on column public.orders.paid_full_date is 'تاريخ اكتمال السداد';

-- الخانتان للوحة فقط: الموقع العام لا يقدر يعبّيهما
drop policy if exists "public cannot set payment details" on public.orders;
create policy "public cannot set payment details" on public.orders
  as restrictive for insert to anon
  with check (payer_name is null and paid_full_date is null);

-- يخلي الواجهة البرمجية تشوف الخانات الجديدة فوراً
notify pgrst, 'reload schema';
