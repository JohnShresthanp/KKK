const jwt = require('jsonwebtoken');
const { PrismaClient } = require('@prisma/client');
const p = new PrismaClient();

(async () => {
  const u = await p.user.findFirst({ where: { role: 'super_admin' } });
  if (!u) { console.log('No super_admin found'); process.exit(1); }
  const t = jwt.sign({ id: u.id, role: u.role }, process.env.JWT_SECRET || 'film_mosaic_secret_key_2024', { expiresIn: '1h' });
  console.log(t);
  await p.$disconnect();
})();
