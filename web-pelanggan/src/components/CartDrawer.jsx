import { X, Trash2, Plus, Minus, ShoppingBag } from 'lucide-react'
import { formatRupiah } from '../lib/formatters'

export default function CartDrawer({
  items,
  onClose,
  onUpdateQty,
  onRemove,
  onCheckout,
}) {
  const subtotal = items.reduce((sum, item) => sum + item.subtotal, 0)

  return (
    <div className="fixed inset-0 z-50 flex items-end sm:items-center justify-center bg-black/55 backdrop-blur-xs">
      <div className="w-full max-w-lg max-h-[88vh] flex flex-col bg-white rounded-t-3xl sm:rounded-2xl overflow-hidden shadow-2xl">
        <div className="px-5 py-4 border-b border-gray-100 flex items-center justify-between">
          <div className="flex items-center gap-2">
            <ShoppingBag className="w-5 h-5 text-maroon" />
            <h2 className="text-lg font-extrabold text-gray-900">
              Keranjang Belanja
            </h2>
          </div>
          <button
            type="button"
            onClick={onClose}
            className="w-8 h-8 rounded-full bg-gray-100 flex items-center justify-center text-gray-600 hover:bg-gray-200 cursor-pointer"
          >
            <X className="w-4 h-4" />
          </button>
        </div>

        <div className="flex-1 overflow-y-auto p-5 space-y-3">
          {items.length === 0 ? (
            <div className="py-12 text-center text-gray-400">
              <ShoppingBag className="w-12 h-12 mx-auto mb-2 opacity-40" />
              <p className="text-sm font-medium">Keranjang masih kosong</p>
            </div>
          ) : (
            items.map((item) => (
              <div
                key={item.cartKey}
                className="p-3.5 rounded-2xl border border-gray-100 bg-gray-50/70 flex flex-col gap-2"
              >
                <div className="flex items-start justify-between gap-2">
                  <div>
                    <h3 className="font-bold text-sm text-gray-900">
                      {item.nama_menu}
                    </h3>
                    {item.jenis_sambal !== '-' && (
                      <p className="text-xs text-gray-500 mt-0.5">
                        {item.level_pedas} • {item.jenis_sambal}
                        {item.sambal_dipisah ? ' (Dipisah)' : ''}
                      </p>
                    )}
                    {item.topping && (
                      <p className="text-xs text-maroon font-medium mt-0.5">
                        + {item.topping}
                      </p>
                    )}
                    {item.catatan && (
                      <p className="text-xs text-gray-500 italic mt-0.5">
                        “{item.catatan}”
                      </p>
                    )}
                  </div>
                  <button
                    type="button"
                    onClick={() => onRemove(item.cartKey)}
                    className="text-red-500 hover:text-red-700 p-1 cursor-pointer"
                    title="Hapus item"
                  >
                    <Trash2 className="w-4 h-4" />
                  </button>
                </div>

                <div className="flex items-center justify-between pt-1">
                  <span className="font-extrabold text-sm text-maroon">
                    {formatRupiah(item.subtotal)}
                  </span>
                  <div className="flex items-center gap-2 bg-white border border-gray-200 rounded-lg px-1.5 py-0.5">
                    <button
                      type="button"
                      onClick={() => onUpdateQty(item.cartKey, item.jumlah - 1)}
                      className="w-6 h-6 flex items-center justify-center text-gray-600 cursor-pointer"
                    >
                      <Minus className="w-3.5 h-3.5" />
                    </button>
                    <span className="text-xs font-extrabold w-5 text-center">
                      {item.jumlah}
                    </span>
                    <button
                      type="button"
                      onClick={() => onUpdateQty(item.cartKey, item.jumlah + 1)}
                      className="w-6 h-6 flex items-center justify-center text-maroon cursor-pointer"
                    >
                      <Plus className="w-3.5 h-3.5" />
                    </button>
                  </div>
                </div>
              </div>
            ))
          )}
        </div>

        {items.length > 0 && (
          <div className="p-5 border-t border-gray-100 bg-white space-y-3">
            <div className="flex items-center justify-between">
              <span className="text-sm text-gray-500 font-medium">
                Subtotal Menu
              </span>
              <span className="text-lg font-extrabold text-maroon">
                {formatRupiah(subtotal)}
              </span>
            </div>
            <button
              type="button"
              onClick={onCheckout}
              className="w-full py-3.5 rounded-xl bg-maroon hover:bg-maroon-dark text-white font-bold text-sm shadow-md transition cursor-pointer"
            >
              Lanjut ke Pembayaran
            </button>
          </div>
        )}
      </div>
    </div>
  )
}
