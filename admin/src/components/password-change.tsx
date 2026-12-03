"use client";

import { FormDrawer, type Field } from "@/components/form-drawer";
import { api } from "@/lib/api";
import { setToken } from "@/lib/auth";

const fields: Field[] = [
  { name: "currentPassword", label: "Одоогийн нууц үг", type: "password", required: true },
  { name: "newPassword", label: "Шинэ нууц үг", type: "password", required: true, hint: "Хамгийн багадаа 8 тэмдэгт. Бусад төхөөрөмж дээр дахин нэвтэрнэ." },
  { name: "repeat", label: "Шинэ нууц үг давтах", type: "password", required: true },
];

export function PasswordChange({ open, onClose }: { open: boolean; onClose: () => void }) {
  return (
    <FormDrawer
      open={open}
      onClose={onClose}
      onSaved={() => {}}
      title="Нууц үг солих"
      fields={fields}
      initial={{}}
      success="Нууц үг солигдлоо."
      onSubmit={async ({ repeat, ...body }) => {
        if (repeat !== body.newPassword) throw new Error("Шинэ нууц үг хоорондоо таарахгүй байна.");
        // The old token stops working; other devices are logged out, this one is not
        const { token } = await api<{ token: string }>("/me/password", { method: "PUT", body });
        setToken(token);
      }}
    />
  );
}
