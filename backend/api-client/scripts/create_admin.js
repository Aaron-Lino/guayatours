const { PrismaClient } = require('@prisma/client');
const bcrypt = require('bcrypt');

const prisma = new PrismaClient();

async function main() {
  const email = 'admin@gmail.com';
  const password = 'GuayTour2026';
  const name = 'Administrador';
  const phone = '+5930000000';

  const adminRole = await prisma.role.findUnique({
    where: { name: 'ADMIN' },
  });

  if (!adminRole) {
    throw new Error('Rol ADMIN no existe. Ejecuta primero el seed.');
  }

  const exists = await prisma.user.findUnique({ where: { email } });
  if (exists) {
    console.log('✅ Admin ya existe:', email);
    return;
  }

  const hashedPassword = await bcrypt.hash(password, 10);

  await prisma.user.create({
    data: {
      email,
      password: hashedPassword,
      name,
      phone,
      roleId: adminRole.id,
      isActive: true,
    },
  });

  console.log('✅ Admin creado correctamente');
  console.log('📧 Email:', email);
  console.log('🔑 Password:', password);
}

main()
  .catch((e) => {
    console.error('❌ Error:', e);
    process.exit(1);
  })
  .finally(async () => {
    await prisma.$disconnect();
  });
