import { createHash } from "crypto";

export function sha256Hex(valor: string): string {
  return createHash("sha256").update(valor).digest("hex");
}
