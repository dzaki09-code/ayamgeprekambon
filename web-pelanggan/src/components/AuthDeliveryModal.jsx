import { useState } from 'react'
import { X, LogIn, UserPlus, Loader2 } from 'lucide-react'
import { supabase } from '../lib/supabase'

export default function AuthDeliveryModal({ onClose, onSuccess }) {
  const [mode, setMode] = useState('login') // 'login' | 'register'
  const [nama, setNama] = useState('')
  const [noHp, setNoHp] = useState('')
  const [email, setEmail] = useState('')
  const [password, setPassword] = useState('')
  const [alamat, setAlamat] = useState('')
  const [patokan, setPatokan] = useState('')
  const [loading, setLoading] = useState(false)
  const [error, setError] = useState('')

  const handleSubmit = async (e) => {
    e.preventDefault()
    setError('')
    setLoading(true)

    try {
      if (mode === 'login') {
        const { data, error: err } = await supabase.auth.signInWithPassword({
          email: email.trim(),
          password,
        })
        if (err) throw err
        onSuccess(data.user)
      } else {
        const { data, error: err } = await supabase.auth.signUp({
          email: email.trim(),
          password,
          options: {
            data: {
              nama: nama.trim(),
              no_hp: noHp.trim(),
              alamat: alamat.trim(),
              patokan: patokan.trim(),
              role: 'pelanggan',
            },
          },
        })
        if (err) throw err
        if (!data.session) {
          throw new Error(
            'Akun berhasil dibuat! Silakan login atau cek email jika verifikasi masih aktif.'
          )
        }
        onSuccess(data.user)
      }
      onClose()
    } catch (err) {
      setError(err.message || 'Terjadi kesalahan autentikasi')
    } finally {
      setLoading(false)
    }
  }

  return (
    <div className="fixed inset-0 z-60 flex items-center justify-center p-4 bg-black/60 backdrop-blur-xs">
      <div className="w-full max-w-md bg-white rounded-2xl overflow-hidden shadow-2xl">
        <div className="px-5 py-4 border-b border-gray-100 flex items-center justify-between">
          <h2 className="text-lg font-extrabold text-gray-900">
            {mode === 'login' ? 'Masuk ke Akun Anda' : 'Daftar Akun Baru'}
          </h2>
          <button
            type="button"
            onClick={onClose}
            className="w-8 h-8 rounded-full bg-gray-100 flex items-center justify-center text-gray-600 cursor-pointer"
          >
            <X className="w-4 h-4" />
          </button>
        </div>

        <div className="p-5">
          {/* Tab Switch */}
          <div className="grid grid-cols-2 gap-1 p-1 bg-gray-100 rounded-xl mb-4">
            <button
              type="button"
              onClick={() => {
                setMode('login')
                setError('')
              }}
              className={`py-2 rounded-lg text-xs font-bold flex items-center justify-center gap-1.5 transition cursor-pointer ${
                mode === 'login' ? 'bg-white text-maroon shadow-xs' : 'text-gray-500'
              }`}
            >
              <LogIn className="w-3.5 h-3.5" /> Masuk
            </button>
            <button
              type="button"
              onClick={() => {
                setMode('register')
                setError('')
              }}
              className={`py-2 rounded-lg text-xs font-bold flex items-center justify-center gap-1.5 transition cursor-pointer ${
                mode === 'register' ? 'bg-white text-maroon shadow-xs' : 'text-gray-500'
              }`}
            >
              <UserPlus className="w-3.5 h-3.5" /> Daftar Baru
            </button>
          </div>

          {error && (
            <div className="mb-3 p-3 rounded-xl bg-red-50 border border-red-200 text-xs text-red-700 font-medium">
              {error}
            </div>
          )}

          <form onSubmit={handleSubmit} className="space-y-3">
            {mode === 'register' && (
              <>
                <div>
                  <label className="block text-xs font-bold text-gray-700 mb-1">
                    Nama Lengkap
                  </label>
                  <input
                    type="text"
                    required
                    value={nama}
                    onChange={(e) => setNama(e.target.value)}
                    placeholder="Contoh: Budi Santoso"
                    className="w-full px-3.5 py-2.5 rounded-xl bg-gray-100 border border-gray-200 text-sm focus:outline-none focus:border-maroon focus:bg-white"
                  />
                </div>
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
              </>
            )}

            <div>
              <label className="block text-xs font-bold text-gray-700 mb-1">
                Email
              </label>
              <input
                type="email"
                required
                value={email}
                onChange={(e) => setEmail(e.target.value)}
                placeholder="email@contoh.com"
                className="w-full px-3.5 py-2.5 rounded-xl bg-gray-100 border border-gray-200 text-sm focus:outline-none focus:border-maroon focus:bg-white"
              />
            </div>

            <div>
              <label className="block text-xs font-bold text-gray-700 mb-1">
                Password (min. 6 karakter)
              </label>
              <input
                type="password"
                required
                minLength={6}
                value={password}
                onChange={(e) => setPassword(e.target.value)}
                placeholder="••••••••"
                className="w-full px-3.5 py-2.5 rounded-xl bg-gray-100 border border-gray-200 text-sm focus:outline-none focus:border-maroon focus:bg-white"
              />
            </div>

            {mode === 'register' && (
              <>
                <div>
                  <label className="block text-xs font-bold text-gray-700 mb-1">
                    Alamat Pengantaran (Sekitar Toko)
                  </label>
                  <input
                    type="text"
                    required
                    value={alamat}
                    onChange={(e) => setAlamat(e.target.value)}
                    placeholder="Jl. Mawar No. 12, RT 02"
                    className="w-full px-3.5 py-2.5 rounded-xl bg-gray-100 border border-gray-200 text-sm focus:outline-none focus:border-maroon focus:bg-white"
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
                    placeholder="Sebelah warung / pagar hitam"
                    className="w-full px-3.5 py-2.5 rounded-xl bg-gray-100 border border-gray-200 text-sm focus:outline-none focus:border-maroon focus:bg-white"
                  />
                </div>
              </>
            )}

            <button
              type="submit"
              disabled={loading}
              className="w-full py-3 rounded-xl bg-maroon hover:bg-maroon-dark text-white font-bold text-sm flex items-center justify-center gap-2 transition cursor-pointer disabled:opacity-60"
            >
              {loading && <Loader2 className="w-4 h-4 animate-spin" />}
              {mode === 'login' ? 'Masuk & Lanjut Pesan' : 'Daftar & Lanjut Pesan'}
            </button>
          </form>
        </div>
      </div>
    </div>
  )
}
