import { useEffect, useState } from 'react'
import {
  X,
  Utensils,
  ShoppingBag,
  Bike,
  Copy,
  Check,
  Upload,
  Loader2,
  Lock,
  UserCheck,
} from 'lucide-react'
import { supabase } from '../lib/supabase'
import { STORE_CONFIG } from '../constants/storeConfig'
import { formatRupiah, generateKodePesanan } from '../lib/formatters'

export default function CheckoutModal({
  items,
  initialTipe,
  user,
  profile,
  onOpenAuth,
  onClose,
  onOrderSuccess,
}) {
  const [tipePesanan, setTipePesanan] = useState(initialTipe || 'Dine-In')
  const [nomorMeja, setNomorMeja] = useState(null)
  const [namaPemesan, setNamaPemesan] = useState(profile?.nama || '')
  const [noHp, setNoHp] = useState(profile?.no_hp || '')
  const [editIdentitas, setEditIdentitas] = useState(false)
  const [waktuAmbil, setWaktuAmbil] = useState(STORE_CONFIG.waktuAmbilOptions[0])

  const [areas, setAreas] = useState([])
  const [selectedAreaId, setSelectedAreaId] = useState(null)
  const [alamat, setAlamat] = useState(profile?.alamat || '')
  const [patokan, setPatokan] = useState(profile?.patokan || '')

  const [metodePembayaran, setMetodePembayaran] = useState(
    initialTipe === 'Delivery' ? 'COD' : 'Bayar di Kasir'
  )
  const [catatanKembalian, setCatatanKembalian] = useState(
    STORE_CONFIG.opsiKembalianCod[0]
  )
  const [buktiFile, setBuktiFile] = useState(null)
  const [copiedDana, setCopiedDana] = useState(false)
  const [catatanPesanan, setCatatanPesanan] = useState('')
  const [loading, setLoading] = useState(false)
  const [error, setError] = useState('')

  useEffect(() => {
    if (profile) {
      setNamaPemesan((prev) => prev || profile.nama || '')
      setNoHp((prev) => prev || profile.no_hp || '')
      setAlamat((prev) => prev || profile.alamat || '')
      setPatokan((prev) => prev || profile.patokan || '')
    }
  }, [profile])

  useEffect(() => {
    async function loadAreas() {
      const { data } = await supabase
        .from('area_delivery')
        .select('*')
        .eq('aktif', true)
        .order('ongkir', { ascending: true })
      if (data && data.length > 0) {
        setAreas(data)
        setSelectedAreaId(data[0].id)
      }
    }
    loadAreas()
  }, [])

  const handleChangeTipe = (tipe) => {
    setTipePesanan(tipe)
    setError('')
    if (tipe === 'Dine-In') {
      setMetodePembayaran('Bayar di Kasir')
    } else if (tipe === 'Take Away') {
      if (metodePembayaran === 'COD') setMetodePembayaran('Bayar di Kasir')
    } else if (tipe === 'Delivery') {
      if (metodePembayaran === 'Bayar di Kasir') setMetodePembayaran('COD')
    }
  }

  const selectedArea = areas.find((a) => a.id === Number(selectedAreaId))
  const subtotal = items.reduce((sum, i) => sum + i.subtotal, 0)
  const ongkir = tipePesanan === 'Delivery' ? selectedArea?.ongkir || 0 : 0
  const totalHarga = subtotal + ongkir

  const copyDana = () => {
    navigator.clipboard?.writeText(STORE_CONFIG.danaNomor.replace(/-/g, ''))
    setCopiedDana(true)
    setTimeout(() => setCopiedDana(false), 2000)
  }

  const handleSubmit = async (e) => {
    e.preventDefault()
    setError('')

    if (tipePesanan === 'Delivery' && !user) {
      setError('Untuk pesanan Delivery, silakan masuk / daftar terlebih dahulu.')
      return
    }
    if (tipePesanan === 'Dine-In' && !nomorMeja) {
      setError('Silakan pilih nomor meja Anda (Meja 1, 2, atau 3).')
      return
    }
    if (!namaPemesan.trim()) {
      setError('Nama pemesan wajib diisi.')
      return
    }
    if (
      (tipePesanan === 'Take Away' || tipePesanan === 'Delivery') &&
      !noHp.trim()
    ) {
      setError('Nomor HP / WhatsApp wajib diisi.')
      return
    }
    if (tipePesanan === 'Delivery' && !alamat.trim()) {
      setError('Alamat pengiriman wajib diisi.')
      return
    }
    if (metodePembayaran === 'DANA' && !buktiFile) {
      setError('Silakan upload screenshot bukti transfer DANA terlebih dahulu.')
      return
    }

    setLoading(true)
    try {
      let buktiUrl = null
      if (metodePembayaran === 'DANA' && buktiFile) {
        const ext = buktiFile.name.split('.').pop()?.toLowerCase() || 'jpg'
        const fileName = `dana_${Date.now()}.${ext}`
        const { error: uploadErr } = await supabase.storage
          .from('payment-proofs')
          .upload(fileName, buktiFile, { upsert: true })
        if (uploadErr) throw uploadErr
        const { data: urlData } = supabase.storage
          .from('payment-proofs')
          .getPublicUrl(fileName)
        buktiUrl = urlData.publicUrl
      }

      const kodePesanan = generateKodePesanan(tipePesanan)
      const statusPembayaran =
        metodePembayaran === 'DANA' ? 'Menunggu Verifikasi' : 'Belum Lunas'

      const { data: pesananData, error: pesananErr } = await supabase
        .from('pesanan')
        .insert({
          kode_pesanan: kodePesanan,
          user_id: user ? user.id : null,
          nama_pemesan: namaPemesan.trim(),
          no_hp: noHp.trim(),
          tipe_pesanan: tipePesanan,
          nomor_meja: tipePesanan === 'Dine-In' ? Number(nomorMeja) : null,
          waktu_ambil: tipePesanan === 'Take Away' ? waktuAmbil : null,
          area_pengantaran:
            tipePesanan === 'Delivery' ? selectedArea?.nama_area || '' : null,
          alamat_pengiriman:
            tipePesanan === 'Delivery'
              ? alamat.trim()
              : tipePesanan === 'Dine-In'
                ? `Meja ${nomorMeja}`
                : 'Ambil di Warung',
          patokan: tipePesanan === 'Delivery' ? patokan.trim() : '',
          metode_pembayaran: metodePembayaran,
          status_pembayaran: statusPembayaran,
          bukti_bayar_url: buktiUrl,
          catatan_kembalian:
            metodePembayaran === 'COD' ? catatanKembalian : '',
          catatan_pesanan: catatanPesanan.trim(),
          subtotal,
          ongkir,
          total_harga: totalHarga,
          status: 'Menunggu',
        })
        .select()
        .single()

      if (pesananErr) throw pesananErr

      const detailRows = items.map((item) => ({
        pesanan_id: pesananData.id,
        menu_id: item.menu_id,
        nama_menu: item.nama_menu,
        jumlah: item.jumlah,
        level_pedas: item.level_pedas,
        jenis_sambal: item.jenis_sambal,
        sambal_dipisah: item.sambal_dipisah,
        topping: item.topping,
        catatan: item.catatan,
        harga_satuan: item.harga_satuan,
        subtotal: item.subtotal,
      }))

      const { error: detailErr } = await supabase
        .from('detail_pesanan')
        .insert(detailRows)

      if (detailErr) throw detailErr

      onOrderSuccess(pesananData)
    } catch (err) {
      setError(err.message || 'Gagal mengirim pesanan. Coba lagi.')
    } finally {
      setLoading(false)
    }
  }

  return (
    <div className="fixed inset-0 z-50 flex items-end sm:items-center justify-center bg-black/55 backdrop-blur-xs">
      <div className="w-full max-w-lg max-h-[92vh] flex flex-col bg-white rounded-t-3xl sm:rounded-2xl overflow-hidden shadow-2xl">
        <div className="px-5 py-4 border-b border-gray-100 flex items-center justify-between">
          <h2 className="text-lg font-extrabold text-gray-900">
            Konfirmasi Pesanan
          </h2>
          <button
            type="button"
            onClick={onClose}
            className="w-8 h-8 rounded-full bg-gray-100 flex items-center justify-center text-gray-600 cursor-pointer"
          >
            <X className="w-4 h-4" />
          </button>
        </div>

        <form onSubmit={handleSubmit} className="flex-1 overflow-y-auto p-5 space-y-5">
          {/* Pilihan Tipe Pesanan */}
          <div>
            <label className="block text-xs font-bold text-gray-500 uppercase tracking-wider mb-2">
              Pilih Layanan
            </label>
            <div className="grid grid-cols-3 gap-2">
              {[
                { id: 'Dine-In', label: 'Dine-In', icon: Utensils },
                { id: 'Take Away', label: 'Take Away', icon: ShoppingBag },
                { id: 'Delivery', label: 'Delivery', icon: Bike },
              ].map((t) => {
                const Icon = t.icon
                const active = tipePesanan === t.id
                return (
                  <button
                    key={t.id}
                    type="button"
                    onClick={() => handleChangeTipe(t.id)}
                    className={`p-3 rounded-xl border flex flex-col items-center gap-1 transition cursor-pointer ${
                      active
                        ? 'bg-maroon-soft border-maroon text-maroon'
                        : 'bg-white border-gray-200 text-gray-600'
                    }`}
                  >
                    <Icon className="w-5 h-5" />
                    <span className="text-xs font-bold">{t.label}</span>
                  </button>
                )
              })}
            </div>
          </div>

          {/* Gate Login Khusus Delivery */}
          {tipePesanan === 'Delivery' && !user ? (
            <div className="p-4 rounded-2xl bg-maroon-soft border border-maroon/20 text-center space-y-3">
              <div className="w-10 h-10 rounded-full bg-maroon text-white flex items-center justify-center mx-auto">
                <Lock className="w-5 h-5" />
              </div>
              <div>
                <h3 className="font-bold text-sm text-gray-900">
                  Login Diperlukan untuk Delivery
                </h3>
                <p className="text-xs text-gray-600 mt-1">
                  Pengantaran khusus area sekitar toko wajib login agar alamat tersimpan dan pengiriman aman.
                </p>
              </div>
              <button
                type="button"
                onClick={onOpenAuth}
                className="w-full py-2.5 rounded-xl bg-maroon text-white font-bold text-xs shadow cursor-pointer"
              >
                Masuk / Daftar Sekarang
              </button>
            </div>
          ) : (
            <>
              {/* Banner Login Cepat untuk Dine-In / Take Away agar tidak isi formulir lagi */}
              {tipePesanan !== 'Delivery' && !user && (
                <div className="p-3 rounded-xl bg-amber-50 border border-amber-200 flex items-center justify-between gap-3">
                  <p className="text-xs text-amber-900 font-medium">
                    Sudah punya akun? Masuk agar nama & no. HP otomatis terisi tanpa isi formulir.
                  </p>
                  <button
                    type="button"
                    onClick={onOpenAuth}
                    className="px-3 py-1.5 rounded-lg bg-maroon text-white text-xs font-bold shrink-0 cursor-pointer"
                  >
                    Masuk
                  </button>
                </div>
              )}

              {/* Dine-In: Meja 1, 2, 3 */}
              {tipePesanan === 'Dine-In' && (
                <div>
                  <label className="block text-xs font-bold text-gray-700 mb-2">
                    Pilih Nomor Meja Tempat Anda Duduk
                  </label>
                  <div className="grid grid-cols-3 gap-2">
                    {STORE_CONFIG.mejaList.map((m) => (
                      <button
                        key={m}
                        type="button"
                        onClick={() => setNomorMeja(m)}
                        className={`py-2.5 rounded-xl text-sm font-extrabold border transition cursor-pointer ${
                          nomorMeja === m
                            ? 'bg-maroon text-white border-maroon shadow-xs'
                            : 'bg-gray-50 text-gray-700 border-gray-200 hover:border-maroon/40'
                        }`}
                      >
                        Meja {m}
                      </button>
                    ))}
                  </div>
                </div>
              )}

              {/* Data Pemesan: Otomatis ringkas jika sudah login */}
              {user && profile && !editIdentitas ? (
                <div className="p-3.5 rounded-xl bg-green-50 border border-green-200 flex items-center justify-between gap-3">
                  <div className="flex items-center gap-2.5 min-w-0">
                    <UserCheck className="w-5 h-5 text-green-700 shrink-0" />
                    <div className="min-w-0">
                      <p className="text-xs font-bold text-green-900 truncate">
                        Pemesan: {namaPemesan || profile.nama}
                      </p>
                      {(noHp || profile.no_hp) && (
                        <p className="text-[11px] text-green-700 truncate">
                          No. HP/WA: {noHp || profile.no_hp}
                        </p>
                      )}
                    </div>
                  </div>
                  <button
                    type="button"
                    onClick={() => setEditIdentitas(true)}
                    className="text-xs font-bold text-maroon hover:underline shrink-0 cursor-pointer"
                  >
                    Ubah
                  </button>
                </div>
              ) : (
                <div className="space-y-3">
                  <div>
                    <label className="block text-xs font-bold text-gray-700 mb-1">
                      Nama Pemesan
                    </label>
                    <input
                      type="text"
                      required
                      value={namaPemesan}
                      onChange={(e) => setNamaPemesan(e.target.value)}
                      placeholder="Masukkan nama Anda"
                      className="w-full px-3.5 py-2.5 rounded-xl bg-gray-100 border border-gray-200 text-sm focus:outline-none focus:border-maroon focus:bg-white"
                    />
                  </div>

                  {(tipePesanan === 'Take Away' || tipePesanan === 'Delivery') && (
                    <div>
                      <label className="block text-xs font-bold text-gray-700 mb-1">
                        No. HP / WhatsApp Aktif
                      </label>
                      <input
                        type="tel"
                        required
                        value={noHp}
                        onChange={(e) => setNoHp(e.target.value)}
                        placeholder="0812xxxxxxxx"
                        className="w-full px-3.5 py-2.5 rounded-xl bg-gray-100 border border-gray-200 text-sm focus:outline-none focus:border-maroon focus:bg-white"
                      />
                    </div>
                  )}
                </div>
              )}

              <div className="space-y-3">

                {tipePesanan === 'Take Away' && (
                  <div>
                    <label className="block text-xs font-bold text-gray-700 mb-1">
                      Perkiraan Waktu Ambil
                    </label>
                    <select
                      value={waktuAmbil}
                      onChange={(e) => setWaktuAmbil(e.target.value)}
                      className="w-full px-3.5 py-2.5 rounded-xl bg-gray-100 border border-gray-200 text-sm focus:outline-none focus:border-maroon focus:bg-white"
                    >
                      {STORE_CONFIG.waktuAmbilOptions.map((opt) => (
                        <option key={opt} value={opt}>
                          {opt}
                        </option>
                      ))}
                    </select>
                  </div>
                )}

                {tipePesanan === 'Delivery' && (
                  <>
                    <div>
                      <label className="block text-xs font-bold text-gray-700 mb-1">
                        Area Pengantaran (Sekitar Toko)
                      </label>
                      <select
                        value={selectedAreaId || ''}
                        onChange={(e) => setSelectedAreaId(e.target.value)}
                        className="w-full px-3.5 py-2.5 rounded-xl bg-gray-100 border border-gray-200 text-sm focus:outline-none focus:border-maroon focus:bg-white"
                      >
                        {areas.map((a) => (
                          <option key={a.id} value={a.id}>
                            {a.nama_area} —{' '}
                            {a.ongkir === 0 ? 'Gratis' : formatRupiah(a.ongkir)}
                          </option>
                        ))}
                      </select>
                    </div>
                    <div>
                      <label className="block text-xs font-bold text-gray-700 mb-1">
                        Alamat Lengkap
                      </label>
                      <textarea
                        rows={2}
                        required
                        value={alamat}
                        onChange={(e) => setAlamat(e.target.value)}
                        placeholder="Jalan, nomor rumah, RT/RW..."
                        className="w-full px-3.5 py-2 rounded-xl bg-gray-100 border border-gray-200 text-sm focus:outline-none focus:border-maroon focus:bg-white"
                      />
                    </div>
                    <div>
                      <label className="block text-xs font-bold text-gray-700 mb-1">
                        Patokan Rumah
                      </label>
                      <input
                        type="text"
                        value={patokan}
                        onChange={(e) => setPatokan(e.target.value)}
                        placeholder="Contoh: sebelah masjid / pagar putih"
                        className="w-full px-3.5 py-2.5 rounded-xl bg-gray-100 border border-gray-200 text-sm focus:outline-none focus:border-maroon focus:bg-white"
                      />
                    </div>
                  </>
                )}
              </div>

              {/* Metode Pembayaran */}
              <div>
                <label className="block text-xs font-bold text-gray-700 mb-2">
                  Metode Pembayaran (Tanpa QRIS)
                </label>
                <div className="space-y-2">
                  {tipePesanan !== 'Delivery' && (
                    <label
                      className={`flex items-center justify-between p-3 rounded-xl border cursor-pointer ${
                        metodePembayaran === 'Bayar di Kasir'
                          ? 'border-maroon bg-maroon-soft/60'
                          : 'border-gray-200'
                      }`}
                    >
                      <div className="flex items-center gap-2.5">
                        <input
                          type="radio"
                          name="pembayaran"
                          checked={metodePembayaran === 'Bayar di Kasir'}
                          onChange={() => setMetodePembayaran('Bayar di Kasir')}
                          className="accent-maroon"
                        />
                        <div>
                          <p className="text-sm font-bold text-gray-900">
                            Bayar di Kasir
                          </p>
                          <p className="text-xs text-gray-500">
                            Bayar tunai / langsung di kasir warung
                          </p>
                        </div>
                      </div>
                    </label>
                  )}

                  {tipePesanan === 'Delivery' && (
                    <label
                      className={`flex items-center justify-between p-3 rounded-xl border cursor-pointer ${
                        metodePembayaran === 'COD'
                          ? 'border-maroon bg-maroon-soft/60'
                          : 'border-gray-200'
                      }`}
                    >
                      <div className="flex items-center gap-2.5">
                        <input
                          type="radio"
                          name="pembayaran"
                          checked={metodePembayaran === 'COD'}
                          onChange={() => setMetodePembayaran('COD')}
                          className="accent-maroon"
                        />
                        <div>
                          <p className="text-sm font-bold text-gray-900">
                            Bayar di Tempat (COD)
                          </p>
                          <p className="text-xs text-gray-500">
                            Bayar tunai ke kurir saat pesanan tiba
                          </p>
                        </div>
                      </div>
                    </label>
                  )}

                  {tipePesanan !== 'Dine-In' && (
                    <label
                      className={`flex items-center justify-between p-3 rounded-xl border cursor-pointer ${
                        metodePembayaran === 'DANA'
                          ? 'border-maroon bg-maroon-soft/60'
                          : 'border-gray-200'
                      }`}
                    >
                      <div className="flex items-center gap-2.5">
                        <input
                          type="radio"
                          name="pembayaran"
                          checked={metodePembayaran === 'DANA'}
                          onChange={() => setMetodePembayaran('DANA')}
                          className="accent-maroon"
                        />
                        <div>
                          <p className="text-sm font-bold text-gray-900">
                            Transfer via DANA
                          </p>
                          <p className="text-xs text-gray-500">
                            Kirim ke nomor DANA toko & upload bukti transfer
                          </p>
                        </div>
                      </div>
                    </label>
                  )}
                </div>

                {/* Opsi Kembalian COD */}
                {metodePembayaran === 'COD' && (
                  <div className="mt-3">
                    <label className="block text-xs font-bold text-gray-700 mb-1">
                      Info Uang Tunai untuk Kurir
                    </label>
                    <select
                      value={catatanKembalian}
                      onChange={(e) => setCatatanKembalian(e.target.value)}
                      className="w-full px-3.5 py-2.5 rounded-xl bg-gray-100 border border-gray-200 text-sm"
                    >
                      {STORE_CONFIG.opsiKembalianCod.map((op) => (
                        <option key={op} value={op}>
                          {op}
                        </option>
                      ))}
                    </select>
                  </div>
                )}

                {/* Info Transfer DANA + Upload Bukti */}
                {metodePembayaran === 'DANA' && (
                  <div className="mt-3 p-3.5 rounded-xl bg-blue-50 border border-blue-200 space-y-3">
                    <div className="flex items-center justify-between">
                      <div>
                        <p className="text-xs font-bold text-blue-900">
                          Nomor DANA Toko ({STORE_CONFIG.danaNama})
                        </p>
                        <p className="text-base font-extrabold text-blue-700">
                          {STORE_CONFIG.danaNomor}
                        </p>
                      </div>
                      <button
                        type="button"
                        onClick={copyDana}
                        className="px-3 py-1.5 rounded-lg bg-white border border-blue-200 text-xs font-bold text-blue-700 flex items-center gap-1 cursor-pointer"
                      >
                        {copiedDana ? (
                          <>
                            <Check className="w-3.5 h-3.5" /> Tersalin
                          </>
                        ) : (
                          <>
                            <Copy className="w-3.5 h-3.5" /> Salin
                          </>
                        )}
                      </button>
                    </div>

                    <div>
                      <label className="block text-xs font-bold text-blue-900 mb-1">
                        Upload Bukti Transfer DANA
                      </label>
                      <label className="flex items-center justify-center gap-2 p-3 rounded-xl border-2 border-dashed border-blue-300 bg-white text-xs font-bold text-blue-700 cursor-pointer hover:bg-blue-50/50">
                        <Upload className="w-4 h-4" />
                        <span>
                          {buktiFile ? buktiFile.name : 'Pilih Screenshot Bukti Transfer'}
                        </span>
                        <input
                          type="file"
                          accept="image/*"
                          className="hidden"
                          onChange={(e) => setBuktiFile(e.target.files?.[0] || null)}
                        />
                      </label>
                    </div>
                  </div>
                )}
              </div>

              {/* Catatan Pesanan */}
              <div>
                <label className="block text-xs font-bold text-gray-700 mb-1">
                  Catatan Tambahan (Opsional)
                </label>
                <input
                  type="text"
                  value={catatanPesanan}
                  onChange={(e) => setCatatanPesanan(e.target.value)}
                  placeholder="Catatan untuk kasir / kurir"
                  className="w-full px-3.5 py-2.5 rounded-xl bg-gray-100 border border-gray-200 text-sm focus:outline-none focus:border-maroon focus:bg-white"
                />
              </div>
            </>
          )}

          {error && (
            <div className="p-3 rounded-xl bg-red-50 border border-red-200 text-xs text-red-700 font-semibold">
              {error}
            </div>
          )}

          {/* Ringkasan & Tombol Pesan */}
          <div className="pt-3 border-t border-gray-100 space-y-2">
            <div className="flex justify-between text-xs text-gray-500">
              <span>Subtotal Menu</span>
              <span>{formatRupiah(subtotal)}</span>
            </div>
            {tipePesanan === 'Delivery' && (
              <div className="flex justify-between text-xs text-gray-500">
                <span>Ongkos Kirim</span>
                <span>{ongkir === 0 ? 'Gratis' : formatRupiah(ongkir)}</span>
              </div>
            )}
            <div className="flex justify-between text-base font-extrabold text-gray-900 pt-1">
              <span>Total Bayar</span>
              <span className="text-maroon">{formatRupiah(totalHarga)}</span>
            </div>

            {!(tipePesanan === 'Delivery' && !user) && (
              <button
                type="submit"
                disabled={loading}
                className="w-full mt-2 py-3.5 rounded-xl bg-maroon hover:bg-maroon-dark text-white font-bold text-sm flex items-center justify-center gap-2 shadow-md transition cursor-pointer disabled:opacity-60"
              >
                {loading && <Loader2 className="w-4 h-4 animate-spin" />}
                Kirim Pesanan Sekarang
              </button>
            )}
          </div>
        </form>
      </div>
    </div>
  )
}
