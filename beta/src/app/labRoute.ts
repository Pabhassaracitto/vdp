export const LAB_HASH = '#/lab/tuong-ung'

/** Route riêng cho prototype; không đưa lab vào navigation chính của Beta. */
export function isLabHash(hash: string): boolean {
  const path = hash.split('?')[0] ?? hash
  return path === '#/lab' || path.startsWith('#/lab/')
}
