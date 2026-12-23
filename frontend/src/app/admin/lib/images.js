// Image uploads for the admin panel.
import { adminFetch } from "./api";

/** Shrinks a photo so it loads fast on phones; small-enough images are sent untouched. */
async function shrinkImage(file, maxSide) {
  const bitmap = await createImageBitmap(file).catch(() => null);
  if (!bitmap) throw new Error("That file could not be read as an image. Use a JPG, PNG or WebP.");
  const scale = Math.min(1, maxSide / Math.max(bitmap.width, bitmap.height));
  if (scale === 1 && file.size <= 500 * 1024) return file;
  const canvas = document.createElement("canvas");
  canvas.width = Math.round(bitmap.width * scale);
  canvas.height = Math.round(bitmap.height * scale);
  const ctx = canvas.getContext("2d");
  ctx.fillStyle = "#ffffff";
  ctx.fillRect(0, 0, canvas.width, canvas.height);
  ctx.drawImage(bitmap, 0, 0, canvas.width, canvas.height);
  const blob = await new Promise((resolve) => canvas.toBlob(resolve, "image/jpeg", 0.86));
  return blob || file;
}

/** Uploads an image to an admin endpoint and returns its public URL. */
export async function uploadImage(path, file, maxSide) {
  const body = new FormData();
  body.append("image", await shrinkImage(file, maxSide), "image");
  return (await adminFetch(path, { method: "POST", body, isForm: true })).image_url;
}
