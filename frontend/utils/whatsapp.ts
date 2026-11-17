// utils/whatsapp.ts

const KYC_URL = process.env.NEXT_PUBLIC_KYC_URL ?? "http://localhost:3000/kyc";

/** ປ່ຽນເບີລາວ 020xxxxxxxx -> 856 20xxxxxxxx (ຮູບແບບສາກົນ ບໍ່ມີ + ແລະ 0 ນຳໜ້າ) */
export const normalizeLaoPhone = (tel: string) => {
  let n = tel.replace(/\D/g, "");
  if (n.startsWith("856")) return n;
  if (n.startsWith("0")) n = n.slice(1);
  return `856${n}`;
};

export const buildKycMessage = (id: string) =>
  [
    "ຂໍ້ມູນຂອງທ່ານໄດ້ຮັບການອະນຸມັດແລ້ວ ✅",
    "",
    `ລະຫັດຂອງທ່ານ: ${id.toUpperCase()}`,
    "",
    "ກະລຸນາໄປຢືນຢັນຕົວຕົນທີ່ລິ້ງນີ້:",
    KYC_URL,
  ].join("\n");

export const buildRejectMessage = (id: string, remark: string) =>
  [
    "ຂໍ້ມູນຂອງທ່ານບໍ່ໄດ້ຮັບການອະນຸມັດ ❌",
    "",
    `ລະຫັດ: ${id.toUpperCase()}`,
    "",
    "ເຫດຜົນ:",
    remark,
    "",
    "ກະລຸນາແກ້ໄຂຂໍ້ມູນ ແລ້ວສະໝັກໃໝ່ອີກຄັ້ງ.",
  ].join("\n");

const toWaLink = (tel: string, message: string) =>
  `https://wa.me/${normalizeLaoPhone(tel)}?text=${encodeURIComponent(message)}`;

export const buildWhatsAppLink = (tel: string, id: string) =>
  toWaLink(tel, buildKycMessage(id));

export const buildWhatsAppRejectLink = (tel: string, id: string, remark: string) =>
  toWaLink(tel, buildRejectMessage(id, remark));