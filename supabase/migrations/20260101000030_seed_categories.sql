-- Seed the 16 service categories, in the fixed display order defined by
-- the schema contract. Emergency (24h) flag is limited to categories where
-- an urgent, safety-related call-out is common: electrical failures,
-- burst pipes, lockouts, and storm roof leaks.

insert into public.categories (name, slug, icon, description, is_emergency, sort_order) values
  ('Eletricista', 'eletricista', 'electrician', 'Instalação e reparo elétrico residencial', true, 1),
  ('Encanador', 'encanador', 'plumber', 'Reparo de vazamentos, tubulações e hidráulica', true, 2),
  ('Pintor', 'pintor', 'painter', 'Pintura residencial interna e externa', false, 3),
  ('Pedreiro', 'pedreiro', 'mason', 'Alvenaria, reformas e reparos de construção', false, 4),
  ('Montador de Móveis', 'montador-de-moveis', 'furniture_assembly', 'Montagem e desmontagem de móveis planejados e modulados', false, 5),
  ('Ar Condicionado', 'ar-condicionado', 'air_conditioning', 'Instalação, limpeza e manutenção de ar condicionado', false, 6),
  ('Chaveiro', 'chaveiro', 'locksmith', 'Abertura de portas, troca e cópia de chaves e fechaduras', true, 7),
  ('Marceneiro', 'marceneiro', 'carpenter', 'Móveis sob medida e reparos em madeira', false, 8),
  ('Limpeza', 'limpeza', 'cleaning', 'Limpeza residencial e pós-obra', false, 9),
  ('Jardinagem', 'jardinagem', 'gardening', 'Manutenção de jardins e paisagismo', false, 10),
  ('Piscina', 'piscina', 'pool', 'Limpeza e manutenção de piscinas', false, 11),
  ('Telhado', 'telhado', 'roofing', 'Reparo de telhados e combate a goteiras', true, 12),
  ('CFTV', 'cftv', 'cctv', 'Instalação e manutenção de câmeras de segurança', false, 13),
  ('Energia Solar', 'energia-solar', 'solar_energy', 'Instalação e manutenção de sistemas de energia solar', false, 14),
  ('Automação Residencial', 'automacao-residencial', 'home_automation', 'Instalação de sistemas de automação e casa inteligente', false, 15),
  ('Impermeabilização', 'impermeabilizacao', 'waterproofing', 'Impermeabilização de lajes, paredes e caixas d''água', false, 16)
on conflict (slug) do nothing;
