import { useState } from 'react'
import { X, Minus, Plus, Flame, UtensilsCrossed } from 'lucide-react'
import { STORE_CONFIG } from '../constants/storeConfig'
import { formatRupiah } from '../lib/formatters'

export default function MenuModal({ menu, onClose, onAddToCart }) {
  const isMinuman = menu.kategori?.toLowerCase().includes('minum')
  const [jumlah, setJumlah] = useState(1)
  const [levelPedas, setLevelPedas] = useState(
    isMinuman ? 'Normal' : STORE_CONFIG.levelPedasList[1]
  )
  const [jenisSambal, setJenisSambal] = useState(
    isMinuman ? '-' : STORE_CONFIG.jenisSambalList[0]
  )
  const [sambalDipisah, setSambalDipisah] = useState(false)
  const [selectedToppings, setSelectedToppings] = useState([])
  const [catatan, setCatatan] = useState('')

  const toggleTopping = (topping) => {
    setSelectedToppings((prev) =>
      prev.some((t) => t.nama === topping.nama)
        ? prev.filter((t) => t.nama !== topping.nama)
        : [...prev, topping]
    )
  }

  const toppingHarga = selectedToppings.reduce((sum, t) => sum + t.harga, 0)
  const hargaSatuan = menu.harga + toppingHarga
  const subtotal = hargaSatuan * jumlah

  const handleSubmit = (e) => {
    e.preventDefault()
    onAddToCart({
      cartKey: `${menu.id}-${levelPedas}-${jenisSambal}-${sambalDipisah}-${selectedToppings.map((t) => t.nama).join(',')}-${catatan}`,
      menu_id: menu.id,
      nama_menu: menu.nama_menu,
      gambar_url: menu.gambar_url,
      jumlah,
      level_pedas: levelPedas,
      jenis_sambal: jenisSambal,
      sambal_dipisah: sambalDipisah,
      topping: selectedToppings.map((t) => t.nama).join(', '),
      catatan: catatan.trim(),
      harga_satuan: hargaSatuan,
      subtotal,
    })
    onClose()
  }

  return (
    <div className="fixed inset-0 z-50 flex items-end sm:items-center justify-center bg-black/55 backdrop-blur-xs">
      <div className="w-full max-w-lg max-h-[90vh] flex flex-col bg-white rounded-t-3xl sm:rounded-2xl overflow-hidden shadow-2xl">
        {/* Header Gambar */}
        <div className="relative h-48 bg-maroon-soft shrink-0">
          {menu.gambar_url ? (
            <img
              src={menu.gambar_url}
              alt={menu.nama_menu}
              className="w-full h-full object-cover"
            />
          ) : (
            <div className="w-full h-full flex flex-col items-center justify-center text-maroon/40">
              <UtensilsCrossed className="w-12 h-12" />
              <span className="text-xs mt-1 font-medium">Ayam Geprek Ambon</span>
            </div>
          )}
          <button
            type="button"
            onClick={onClose}
            className="absolute top-3 right-3 w-9 h-9 rounded-full bg-white/90 text-gray-800 flex items-center justify-center shadow hover:bg-white cursor-pointer"
          >
            <X className="w-5 h-5" />
          </button>
        </div>

        <form onSubmit={handleSubmit} className="flex-1 overflow-y-auto p-5 space-y-5">
          <div>
            <div className="flex items-start justify-between gap-2">
              <h2 className="text-xl font-extrabold text-gray-900">{menu.nama_menu}</h2>
              <span className="text-lg font-extrabold text-maroon shrink-0">
                {formatRupiah(menu.harga)}
              </span>
            </div>
            <p className="text-sm text-gray-500 mt-1">{menu.deskripsi}</p>
          </div>

          {!isMinuman && (
            <>
              {/* Level Pedas */}
              <div>
                <label className="flex items-center gap-1.5 text-sm font-bold text-gray-800 mb-2">
                  <Flame className="w-4 h-4 text-maroon" />
                  Pilih Level Pedas
                </label>
                <div className="grid grid-cols-2 gap-2">
                  {STORE_CONFIG.levelPedasList.map((lv) => (
                    <button
                      key={lv}
                      type="button"
                      onClick={() => setLevelPedas(lv)}
                      className={`px-3 py-2 rounded-xl text-xs font-semibold border text-left transition cursor-pointer ${
                        levelPedas === lv
                          ? 'bg-maroon text-white border-maroon'
                          : 'bg-gray-50 text-gray-700 border-gray-200 hover:border-maroon/40'
                      }`}
                    >
                      {lv}
                    </button>
                  ))}
                </div>
              </div>

              {/* Jenis Sambal */}
              <div>
                <label className="block text-sm font-bold text-gray-800 mb-2">
                  Pilih Jenis Sambal
                </label>
                <div className="flex flex-wrap gap-2">
                  {STORE_CONFIG.jenisSambalList.map((sambal) => (
                    <button
                      key={sambal}
                      type="button"
                      onClick={() => setJenisSambal(sambal)}
                      className={`px-3 py-1.5 rounded-full text-xs font-semibold border transition cursor-pointer ${
                        jenisSambal === sambal
                          ? 'bg-maroon-soft text-maroon border-maroon'
                          : 'bg-white text-gray-600 border-gray-200'
                      }`}
                    >
                      {sambal}
                    </button>
                  ))}
                </div>

                <label className="mt-3 flex items-center gap-2.5 text-sm text-gray-700 cursor-pointer select-none">
                  <input
                    type="checkbox"
                    checked={sambalDipisah}
                    onChange={(e) => setSambalDipisah(e.target.checked)}
                    className="w-4 h-4 accent-maroon rounded"
                  />
                  <span>Sambal dipisah</span>
                </label>
              </div>

              {/* Topping Tambahan */}
              <div>
                <label className="block text-sm font-bold text-gray-800 mb-2">
                  Topping Tambahan (Opsional)
                </label>
                <div className="space-y-2">
                  {STORE_CONFIG.toppingList.map((t) => {
                    const checked = selectedToppings.some((x) => x.nama === t.nama)
                    return (
                      <label
                        key={t.nama}
                        className={`flex items-center justify-between p-2.5 rounded-xl border cursor-pointer transition ${
                          checked
                            ? 'border-maroon bg-maroon-soft/60'
                            : 'border-gray-200 bg-white'
                        }`}
                      >
                        <div className="flex items-center gap-2.5">
                          <input
                            type="checkbox"
                            checked={checked}
                            onChange={() => toggleTopping(t)}
                            className="w-4 h-4 accent-maroon rounded"
                          />
                          <span className="text-sm font-medium text-gray-800">
                            {t.nama}
                          </span>
                        </div>
                        <span className="text-xs font-bold text-maroon">
                          +{formatRupiah(t.harga)}
                        </span>
                      </label>
                    )
                  })}
                </div>
              </div>
            </>
          )}

          {/* Catatan */}
          <div>
            <label className="block text-sm font-bold text-gray-800 mb-1.5">
              Catatan Khusus (Opsional)
            </label>
            <input
              type="text"
              value={catatan}
              onChange={(e) => setCatatan(e.target.value)}
              placeholder="Contoh: tanpa timun, paha atas, dll."
              className="w-full px-3.5 py-2.5 rounded-xl bg-gray-100 border border-gray-200 text-sm focus:outline-none focus:border-maroon focus:bg-white"
            />
          </div>

          {/* Footer Jumlah & Submit */}
          <div className="pt-2 border-t border-gray-100 flex items-center gap-3">
            <div className="flex items-center gap-2 bg-gray-100 rounded-xl px-2 py-1.5">
              <button
                type="button"
                onClick={() => setJumlah((j) => Math.max(1, j - 1))}
                className="w-8 h-8 rounded-lg bg-white flex items-center justify-center text-gray-700 shadow-xs cursor-pointer"
              >
                <Minus className="w-4 h-4" />
              </button>
              <span className="w-7 text-center font-extrabold text-sm">{jumlah}</span>
              <button
                type="button"
                onClick={() => setJumlah((j) => j + 1)}
                className="w-8 h-8 rounded-lg bg-white flex items-center justify-center text-maroon shadow-xs cursor-pointer"
              >
                <Plus className="w-4 h-4" />
              </button>
            </div>

            <button
              type="submit"
              className="flex-1 py-3 px-4 rounded-xl bg-maroon hover:bg-maroon-dark text-white font-bold text-sm shadow-md transition cursor-pointer"
            >
              Tambah • {formatRupiah(subtotal)}
            </button>
          </div>
        </form>
      </div>
    </div>
  )
}
