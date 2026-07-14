import { PrismaClient } from '@prisma/client';
import bcrypt from 'bcrypt';

const prisma = new PrismaClient();

const username = process.argv[2] || 'admin';
const email = process.argv[3] || 'admin@filmmosaic.com';
const password = process.argv[4] || 'Admin@123';

async function createSuperAdmin() {
  const existing = await prisma.user.findFirst({
    where: { OR: [{ username }, { email }] },
  });

  if (existing) {
    console.log(`User "${username}" or email "${email}" already exists (id: ${existing.id}, role: ${existing.role}).`);
    if (existing.role !== 'super_admin') {
      const hash = await bcrypt.hash(password, 10);
      await prisma.user.update({
        where: { id: existing.id },
        data: { role: 'super_admin', password: hash, is_email_verified: true },
      });
      console.log(`Promoted "${existing.username}" to super_admin and reset password.`);
    } else {
      console.log('Already a super_admin. No changes needed.');
    }
  } else {
    const hash = await bcrypt.hash(password, 10);
    const user = await prisma.user.create({
      data: {
        username,
        email,
        password: hash,
        role: 'super_admin',
        is_email_verified: true,
      },
    });

    await prisma.list.createMany({
      data: [
        { userId: user.id, name: 'Watchlist', isSystem: true, systemType: 'watchlist' },
        { userId: user.id, name: 'Liked Movies', isSystem: true, systemType: 'liked' },
        { userId: user.id, name: 'Watched', isSystem: true, systemType: 'watched' },
      ],
      skipDuplicates: true,
    });

    console.log(`Super admin created successfully!`);
    console.log(`  Username: ${username}`);
    console.log(`  Email:    ${email}`);
    console.log(`  Password: ${password}`);
    console.log(`  Role:     super_admin`);
    console.log(`  User ID:  ${user.id}`);
  }

  await prisma.$disconnect();
}

createSuperAdmin().catch((e) => {
  console.error('Error:', e.message);
  process.exit(1);
});
