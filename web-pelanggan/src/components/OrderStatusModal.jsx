import { useEffect, useState } from 'react'
import { X, RefreshCw, CheckCircle2, Clock, ChefHat, Bike, PackageCheck, XCircle } from 'lucide-react'
import { supabase } from '../lib/supabase'
import { formatRupiah } from '../lib/formatters'

export default function OrderStatusModal({ kodePesanan, onClose }) {
  const [order, setOrder] = useState(null)
  const [details, setDetails] = useState([])
  const [loading, setLoading] = useState(true)

  const fetchOrder = async () => {
    const { data } = await supabase
      .from('pesanan')
      .select('*')
      .eq('kode_pesanan', kodePesanan)
      .maybeSingle()

    if (data) {
      setOrder(data)
      const { data: det } = await supabase
        .from('detail_pesanan')
        .select('*')
        .eq('pesanan_id', data.id)
      setDetails(det || [])
    }
    setLoading(false)
  }

  useEffect(() => {
    fetchOrder()
  }, [kodePesanan])

  useEffect(() => {
    if (!order?.id) return
    const channel = supabase
      .channel(`order-status-${order.id}`)
      .on(
        'postgres_changes',
        {
          event: 'UPDATE',
          schema: 'public',
          table: 'pesanan',
          filter: `id=eq.${order.id}`,
        },
        (payload) => {
          setOrder(payload.new)
        }
      )
      .subscribe()

    return () => {
      supabase.removeChannel(channel)
    }
  }, [order?.id])

  const steps =
    order?.tipe_pesanan === 'Delivery'
      ? [
          { key: 'Menunggu', label: 'Menunggu Konfirmasi', icon: Clock },
          { key: 'Dimasak', label: 'Sedang Dimasak', icon: ChefHat },
          { key: 'Diantar', label: 'Dalam Pengantaran', icon: Bike },
          { key: 'Selesai', label: 'Selesai', icon: CheckCircle2 },
        ]
      : order?.tipe_pesanan === 'Take Away'
        ? [
            { key: 'Menunggu', label: 'Menunggu Konfirmasi', icon: Clock },
            { key: 'Dimasak', label: 'Sedang Dimasak', icon: ChefHat },
            { key: 'Siap Diambil', label: 'Siap Diambil', icon: PackageCheck },
            { key: 'Selesai', label: 'Selesai', icon: CheckCircle2 },
          ]
        : [
            { key: 'Menunggu', label: 'Menunggu Konfirmasi', icon: Clock },
            { key: 'Dimasak', label: 'Sedang Dimasak', icon: ChefHat },
            { key: 'Selesai', label: 'Diantar ke Meja / Selesai', icon: CheckCircle2 },
          ]

  const currentIdx = steps.findIndex((s) => s.key === order?.status)

  return (
    <div className="fixed inset-0 z-50 flex items-end sm:items-center justify-center bg-black/55 backdrop-blur-xs">
      <div className="w-full max-w-lg max-h-[90vh] flex flex-col bg-white rounded-t-3xl sm:rounded-2xl overflow-hidden shadow-2xl">
        <div className="px-5 py-4 border-b border-gray-100 flex items-center justify-between">
          <div>
            <p className="text-xs text-gray-500 font-semibold">Status Pesanan Realtime</p>
            <h2 className="text-lg font-extrabold text-maroon">{kodePesanan}</h2>
          </div>
          <div className="flex items-center gap-2">
            <button
              type="button"
              onClick={fetchOrder}
              className="w-8 h-8 rounded-full bg-gray-100 flex items-center justify-center text-gray-600 hover:bg-gray-200 cursor-pointer"
              title="Refresh"
            >
              <RefreshCw className="w-4 h-4" />
            </button>
            <button
              type="button"
              onClick={onClose}
              className="w-8 h-8 rounded-full bg-gray-100 flex items-center justify-center text-gray-600 cursor-pointer"
            >
              <X className="w-4 h-4" />
            </button>
          </div>
        </div>

        <div className="flex-1 overflow-y-auto p-5 space-y-5">
          {loading ? (
            <div className="py-12 text-center text-sm text-gray-500">
              Memuat status pesanan...
            </div>
          ) : !order ? (
            <div className="py-12 text-center text-sm text-gray-500">
              Pesanan tidak ditemukan.
            </div>
          ) : (
            <>
              {/* Info Layanan & Pembayaran */}
              <div className="p-4 rounded-2xl bg-maroon-soft/70 border border-maroon/15 space-y-1.5">
                <div className="flex items-center justify-between">
                  <span className="text-sm font-extrabold text-gray-900">
                    {order.nama_pemesan}
                  </span>
                  <span className="px-2.5 py-0.5 rounded-full text-xs font-bold bg-white text-maroon border border-maroon/20">
                    {order.tipe_pesanan}
                    {order.nomor_meja ? ` • Meja ${order.nomor_meja}` : ''}
                  </span>
                </div>
                <p className="text-xs text-gray-600">
                  Pembayaran: <strong>{order.metode_pembayaran}</strong> ({order.status_pembayaran})
                </p>
                {order.waktu_ambil && (
                  <p className="text-xs text-gray-600">
                    Waktu Ambil: <strong>{order.waktu_ambil}</strong>
                  </p>
                )}
                {order.tipe_pesanan === 'Delivery' && (
                  <p className="text-xs text-gray-600">
                    Alamat: {order.alamat_pengiriman}
                    {order.patokan ? ` (${order.patokan})` : ''}
                  </p>
                )}
              </div>

              {/* Progress Steps */}
              {order.status === 'Ditolak' ? (
                <div className="p-4 rounded-2xl bg-red-50 border border-red-200 flex items-center gap-3 text-red-700">
                  <XCircle className="w-6 h-6 shrink-0" />
                  <div>
                    <p className="font-bold text-sm">Pesanan Ditolak</p>
                    <p className="text-xs">Silakan hubungi kasir atau coba pesan kembali.</p>
                  </div>
                </div>
              ) : (
                <div className="space-y-3">
                  {steps.map((step, idx) => {
                    const Icon = step.icon
                    const done = currentIdx >= idx
                    const active = currentIdx === idx
                    return (
                      <div key={step.key} className="flex items-center gap-3">
                        <div
                          className={`w-9 h-9 rounded-full flex items-center justify-center shrink-0 transition ${
                            done
                              ? 'bg-maroon text-white shadow-sm'
                              : 'bg-gray-100 text-gray-400'
                          }`}
                        >
                          <Icon className="w-4 h-4" />
                        </div>
                        <div className="flex-1">
                          <p
                            className={`text-sm font-bold ${
                              done ? 'text-gray-900' : 'text-gray-400'
                            }`}
                          >
                            {step.label}
                          </p>
                          {active && (
                            <p className="text-xs text-maroon font-semibold">
                              Status saat ini • Diperbarui otomatis
                            </p>
                          )}
                        </div>
                      </div>
                    )
                  })}
                </div>
              )}

              {/* Rincian Item */}
              <div className="border-t border-gray-100 pt-4 space-y-2">
                <h3 className="text-xs font-bold text-gray-500 uppercase tracking-wider">
                  Rincian Pesanan
                </h3>
                {details.map((d) => (
                  <div key={d.id} className="flex justify-between text-sm">
                    <span className="text-gray-700">
                      {d.jumlah}x {d.nama_menu}
                    </span>
                    <span className="font-bold text-gray-900">
                      {formatRupiah(d.subtotal)}
                    </span>
                  </div>
                ))}
                {order.ongkir > 0 && (
                  <div className="flex justify-between text-xs text-gray-500">
                    <span>Ongkir</span>
                    <span>{formatRupiah(order.ongkir)}</span>
                  </div>
                )}
                <div className="flex justify-between text-base font-extrabold text-maroon pt-2 border-t border-gray-100">
                  <span>Total</span>
                  <span>{formatRupiah(order.total_harga)}</span>
                </div>
              </div>
            </>
          )}
        </div>
      </div>
    </div>
  )
}
