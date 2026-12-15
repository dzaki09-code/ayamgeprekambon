export function formatRupiah(angka) {
  return new Intl.NumberFormat('id-ID', {
    style: 'currency',
    currency: 'IDR',
    minimumFractionDigits: 0,
  }).format(angka || 0)
}

export function generateKodePesanan(tipe) {
  const prefix = tipe === 'Dine-In' ? 'DI' : tipe === 'Take Away' ? 'TA' : 'DL'
  const random = Math.floor(1000 + Math.random() * 9000)
  return `AGA-${prefix}-${random}`
}
