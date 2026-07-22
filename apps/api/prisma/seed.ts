import {
  PrismaClient,
  AlertCategory,
  AlertSeverity,
  AlertStatus,
  AlertTargetType,
  Role,
  AccountStatus,
  ResourceType,
} from '@prisma/client';
import * as bcrypt from 'bcrypt';

const prisma = new PrismaClient();

async function main() {
  const admin = await prisma.user.upsert({
    where: { email: 'admin@ethioalert.gov.et' },
    update: {},
    create: {
      email: 'admin@ethioalert.gov.et',
      fullName: 'EthioAlert Super Administrator',
      region: 'Addis Ababa',
      passwordHash: await bcrypt.hash('Admin@EthioAlert1!', 12),
      roles: [Role.SUPER_ADMINISTRATOR],
      accountStatus: AccountStatus.ACTIVE,
    },
  });

  const resources = [
    {
      type: ResourceType.HOSPITAL,
      name: 'Tikur Anbessa Specialized Hospital',
      phone: '+251115515800',
      region: 'Addis Ababa',
      lat: 9.0183,
      lng: 38.7613,
    },
    {
      type: ResourceType.POLICE,
      name: 'Addis Ababa Police Commission',
      phone: '991',
      region: 'Addis Ababa',
      lat: 9.032,
      lng: 38.749,
    },
    {
      type: ResourceType.FIRE_STATION,
      name: 'Addis Ababa Fire & Emergency',
      phone: '939',
      region: 'Addis Ababa',
      lat: 9.01,
      lng: 38.76,
    },
    {
      type: ResourceType.SHELTER,
      name: 'Community Emergency Shelter — Bole',
      phone: null,
      region: 'Addis Ababa',
      zone: 'Bole',
      lat: 8.995,
      lng: 38.789,
    },
  ];

  for (const resource of resources) {
    const existing = await prisma.emergencyResource.findFirst({
      where: { name: resource.name, region: resource.region },
    });
    if (!existing) {
      await prisma.emergencyResource.create({ data: resource });
    }
  }

  const sampleId = '00000000-0000-4000-8000-000000000001';
  await prisma.alert.upsert({
    where: { id: sampleId },
    update: {},
    create: {
      id: sampleId,
      title: 'EthioAlert platform readiness notice',
      body: 'This is a sample published public safety alert used to verify the EthioAlert distribution pipeline.',
      category: AlertCategory.PUBLIC_SAFETY_WARNING,
      severity: AlertSeverity.INFORMATION,
      status: AlertStatus.PUBLISHED,
      targetType: AlertTargetType.NATIONAL,
      isNational: true,
      createdById: admin.id,
      verifiedById: admin.id,
      publishedAt: new Date(),
      verificationBadge: 'Verified',
    },
  });

  console.info('Seed complete. Admin login: admin@ethioalert.gov.et / Admin@EthioAlert1!');
}

main()
  .catch((error) => {
    console.error(error);
    process.exit(1);
  })
  .finally(async () => {
    await prisma.$disconnect();
  });
