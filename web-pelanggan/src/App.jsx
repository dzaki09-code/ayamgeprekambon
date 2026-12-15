import { useEffect, useMemo, useState } from 'react'
import {
  Search,
  ShoppingBag,
  Utensils,
  Bike,
  Flame,
  Star,
  Plus,
  ClipboardList,
  UserCheck,
  LogOut,
  UtensilsCrossed,
} from 'lucide-react'
import { supabase } from './lib/supabase'
import { formatRupiah } from './lib/formatters'
import { STORE_CONFIG } from './constants/storeConfig'
import MenuModal from './components/MenuModal'
import CartDrawer from './components/CartDrawer'
import CheckoutModal from './components/CheckoutModal'
import AuthDeliveryModal from './components/AuthDeliveryModal'
import OrderStatusModal from './components/OrderStatusModal'

export default function App() {
  const [menus, setMenus] = useState([])
  const [loadingMenu, setLoadingMenu] = useState(true)
  const [kategoriAktif, setKategoriAktif] = useState('Semua')
  const [keyword, setKeyword] = useState('')
  const [selectedTipe, setSelectedTipe] = useState('Dine-In')

  // Cart & Modals
  const [cart, setCart] = useState(() => {
    try {
      return JSON.parse(localStorage.getItem('aga_cart') || '[]')
    } catch {
      return []
    }
  })
  const [selectedMenu, setSelectedMenu] = useState(null)
  const [showCart, setShowCart] = useState(false)
  const [showCheckout, setShowCheckout] = useState(false)
  const [showAuth, setShowAuth] = useState(false)
  const [trackingCode, setTrackingCode] = useState(
    () => localStorage.getItem('aga_last_order') || ''
  )
  const [showTracking, setShowTracking] = useState(false)

  // Auth untuk Delivery
  const [user, setUser] = useState(null)
  const [profile, setProfile] = useState(null)

  useEffect(() => {
    localStorage.setItem('aga_cart', JSON.stringify(cart))
  }, [cart])

  // Load Auth Session
  useEffect(() => {
    supabase.auth.getSession().then(({ data }) => {
      setUser(data.session?.user || null)
    })
    const { data: listener } = supabase.auth.onAuthStateChange((_event, session) => {
      setUser(session?.user || null)
    })
    return () => listener.subscription.unsubscribe()
  }, [])

  // Load Profile ketika user login
  useEffect(() => {
    if (!user) {
      setProfile(null)
      return
    }
    supabase
      .from('profiles')
      .select('*')
      .eq('id', user.id)
      .maybeSingle()
      .then(({ data }) => setProfile(data || null))
  }, [user])

  // Load Menu & Subscribe Realtime Menu
  const fetchMenus = async () => {
    const { data } = await supabase
      .from('menu')
      .select('*')
      .order('id', { ascending: true })
    if (data) setMenus(data)
    setLoadingMenu(false)
  }

  useEffect(() => {
    fetchMenus()
    const channel = supabase
      .channel('menu-updates')
      .on(
        'postgres_changes',
        { event: '*', schema: 'public', table: 'menu' },
        () => fetchMenus()
      )
      .subscribe()
    return () => supabase.removeChannel(channel)
  }, [])

  const kategoriList = useMemo(() => {
    const unique = Array.from(new Set(menus.map((m) => m.kategori))).filter(Boolean)
    return ['Semua', ...unique]
  }, [menus])

  const filteredMenus = useMemo(() => {
    return menus.filter((m) => {
      const matchKat = kategoriAktif === 'Semua' || m.kategori === kategoriAktif
      const matchKey =
        !keyword.trim() ||
        m.nama_menu.toLowerCase().includes(keyword.trim().toLowerCase())
      return matchKat && matchKey
    })
  }, [menus, kategoriAktif, keyword])

  const handleAddToCart = (newItem) => {
    setCart((prev) => {
      const existing = prev.find((i) => i.cartKey === newItem.cartKey)
      if (existing) {
        return prev.map((i) =>
          i.cartKey === newItem.cartKey
            ? {
                ...i,
                jumlah: i.jumlah + newItem.jumlah,
                subtotal: (i.jumlah + newItem.jumlah) * i.harga_satuan,
              }
            : i
        )
      }
      return [...prev, newItem]
    })
  }

  const handleUpdateQty = (cartKey, newQty) => {
    if (newQty <= 0) {
      setCart((prev) => prev.filter((i) => i.cartKey !== cartKey))
      return
    }
    setCart((prev) =>
      prev.map((i) =>
        i.cartKey === cartKey
          ? { ...i, jumlah: newQty, subtotal: newQty * i.harga_satuan }
          : i
      )
    )
  }

  const handleRemoveCart = (cartKey) => {
    setCart((prev) => prev.filter((i) => i.cartKey !== cartKey))
  }

  const totalItems = cart.reduce((sum, i) => sum + i.jumlah, 0)
  const totalCartHarga = cart.reduce((sum, i) => sum + i.subtotal, 0)

  const handleOrderSuccess = (pesananData) => {
    setCart([])
    localStorage.setItem('aga_last_order', pesananData.kode_pesanan)
    setTrackingCode(pesananData.kode_pesanan)
    setShowCheckout(false)
    setShowTracking(true)
  }

  return (
    <div className="min-h-screen pb-28 bg-[#F8F8FA]">
      {/* Header Sticky */}
      <header className="sticky top-0 z-30 bg-white/95 backdrop-blur-md border-b border-gray-200/80">
        <div className="max-w-3xl mx-auto px-4 py-3 flex items-center justify-between gap-3">
          <div className="flex items-center gap-2.5">
            <div className="w-10 h-10 rounded-xl bg-maroon text-white flex items-center justify-center font-display font-extrabold text-lg shadow-sm">
              AG
            </div>
            <div>
              <h1 className="text-base font-extrabold text-gray-900 leading-tight">
                {STORE_CONFIG.namaToko}
              </h1>
              <p className="text-[11px] text-gray-500 font-medium">
                {STORE_CONFIG.tagline}
              </p>
            </div>
          </div>

          <div className="flex items-center gap-2">
            {trackingCode && (
              <button
                type="button"
                onClick={() => setShowTracking(true)}
                className="px-3 py-1.5 rounded-xl bg-amber-100 text-amber-900 text-xs font-bold flex items-center gap-1.5 hover:bg-amber-200 cursor-pointer"
              >
                <ClipboardList className="w-3.5 h-3.5" /> Lacak
              </button>
            )}
            {user ? (
              <button
                type="button"
                onClick={() => supabase.auth.signOut()}
                className="px-2.5 py-1.5 rounded-xl bg-gray-100 text-gray-700 text-xs font-bold flex items-center gap-1.5 cursor-pointer hover:bg-gray-200"
                title="Keluar akun"
              >
                <UserCheck className="w-3.5 h-3.5 text-green-600" />
                <span className="hidden sm:inline max-w-24 truncate">
                  {profile?.nama?.split(' ')[0] || 'Akun'}
                </span>
                <LogOut className="w-3 h-3" />
              </button>
            ) : (
              <button
                type="button"
                onClick={() => setShowAuth(true)}
                className="px-3 py-1.5 rounded-xl bg-maroon-soft text-maroon text-xs font-bold hover:bg-maroon/15 cursor-pointer"
              >
                Masuk
              </button>
            )}
          </div>
        </div>
      </header>

      <main className="max-w-3xl mx-auto px-4 pt-4 space-y-5">
        {/* Hero Banner & Pilihan Mode Pesan */}
        <section className="rounded-2xl bg-gradient-to-br from-maroon to-maroon-dark text-white p-5 shadow-lg relative overflow-hidden">
          <div className="relative z-10 space-y-3">
            <span className="inline-flex items-center gap-1 px-2.5 py-1 rounded-full bg-gold text-gray-950 text-[11px] font-extrabold">
              <Flame className="w-3.5 h-3.5" /> Pesan Cepat Tanpa Download Aplikasi
            </span>
            <h2 className="text-xl sm:text-2xl font-extrabold leading-snug">
              Geprek Renyah, Sambal Segar Langsung dari Dapur!
            </h2>

            {/* Quick Mode Selector */}
            <div className="grid grid-cols-3 gap-2 pt-1">
              {[
                { id: 'Dine-In', label: 'Dine-In', sub: 'Meja 1-3', icon: Utensils },
                { id: 'Take Away', label: 'Take Away', sub: 'Tanpa Login', icon: ShoppingBag },
                { id: 'Delivery', label: 'Delivery', sub: 'Sekitar Toko', icon: Bike },
              ].map((m) => {
                const Icon = m.icon
                const active = selectedTipe === m.id
                return (
                  <button
                    key={m.id}
                    type="button"
                    onClick={() => {
                      setSelectedTipe(m.id)
                      if (m.id === 'Delivery' && !user) {
                        setShowAuth(true)
                      }
                    }}
                    className={`p-2.5 rounded-xl text-left transition border cursor-pointer ${
                      active
                        ? 'bg-white text-maroon border-white shadow'
                        : 'bg-white/10 text-white border-white/20 hover:bg-white/20'
                    }`}
                  >
                    <Icon className="w-4 h-4 mb-1" />
                    <p className="text-xs font-extrabold leading-none">{m.label}</p>
                    <p
                      className={`text-[10px] mt-0.5 ${
                        active ? 'text-gray-500' : 'text-white/75'
                      }`}
                    >
                      {m.sub}
                    </p>
                  </button>
                )
              })}
            </div>
          </div>
        </section>

        {/* Search & Filter Kategori */}
        <section className="space-y-3">
          <div className="relative">
            <Search className="w-4 h-4 text-gray-400 absolute left-3.5 top-1/2 -translate-y-1/2" />
            <input
              type="text"
              value={keyword}
              onChange={(e) => setKeyword(e.target.value)}
              placeholder="Cari ayam geprek, mie pedas, minuman..."
              className="w-full pl-10 pr-4 py-2.5 rounded-xl bg-white border border-gray-200 text-sm focus:outline-none focus:border-maroon"
            />
          </div>

          <div className="flex gap-2 overflow-x-auto pb-1 no-scrollbar">
            {kategoriList.map((kat) => (
              <button
                key={kat}
                type="button"
                onClick={() => setKategoriAktif(kat)}
                className={`px-3.5 py-1.5 rounded-full text-xs font-bold whitespace-nowrap transition cursor-pointer ${
                  kategoriAktif === kat
                    ? 'bg-maroon text-white shadow-xs'
                    : 'bg-white text-gray-600 border border-gray-200 hover:border-maroon/40'
                }`}
              >
                {kat}
              </button>
            ))}
          </div>
        </section>

        {/* Daftar Menu */}
        <section>
          {loadingMenu ? (
            <div className="grid grid-cols-1 sm:grid-cols-2 gap-3">
              {[1, 2, 3, 4].map((n) => (
                <div
                  key={n}
                  className="h-32 rounded-2xl bg-white border border-gray-100 animate-pulse"
                />
              ))}
            </div>
          ) : filteredMenus.length === 0 ? (
            <div className="py-12 text-center bg-white rounded-2xl border border-gray-100 text-gray-400 text-sm">
              Menu tidak ditemukan.
            </div>
          ) : (
            <div className="grid grid-cols-1 sm:grid-cols-2 gap-3">
              {filteredMenus.map((menu) => {
                const habis = !menu.tersedia || menu.stok_porsi <= 0
                return (
                  <div
                    key={menu.id}
                    onClick={() => !habis && setSelectedMenu(menu)}
                    className={`bg-white rounded-2xl border border-gray-200/80 p-3 flex gap-3 transition ${
                      habis
                        ? 'opacity-60 cursor-not-allowed'
                        : 'hover:border-maroon/40 hover:shadow-md cursor-pointer'
                    }`}
                  >
                    {/* Thumbnail */}
                    <div className="w-24 h-24 rounded-xl bg-maroon-soft shrink-0 overflow-hidden relative">
                      {menu.gambar_url ? (
                        <img
                          src={menu.gambar_url}
                          alt={menu.nama_menu}
                          className="w-full h-full object-cover"
                        />
                      ) : (
                        <div className="w-full h-full flex items-center justify-center text-maroon/40">
                          <UtensilsCrossed className="w-7 h-7" />
                        </div>
                      )}
                      {menu.is_terlaris && !habis && (
                        <span className="absolute top-1.5 left-1.5 px-1.5 py-0.5 rounded-md bg-gold text-gray-950 text-[9px] font-extrabold">
                          Terlaris
                        </span>
                      )}
                      {habis && (
                        <div className="absolute inset-0 bg-black/55 flex items-center justify-center">
                          <span className="text-[11px] font-extrabold text-white uppercase tracking-wider">
                            Habis
                          </span>
                        </div>
                      )}
                    </div>

                    {/* Info */}
                    <div className="flex-1 flex flex-col justify-between min-w-0">
                      <div>
                        <div className="flex items-center justify-between gap-1">
                          <span className="text-[10px] font-bold text-maroon uppercase">
                            {menu.kategori}
                          </span>
                          <span className="inline-flex items-center gap-0.5 text-[11px] font-bold text-amber-600">
                            <Star className="w-3 h-3 fill-amber-400 text-amber-400" />
                            {menu.rating || 4.8}
                          </span>
                        </div>
                        <h3 className="font-extrabold text-sm text-gray-900 truncate mt-0.5">
                          {menu.nama_menu}
                        </h3>
                        <p className="text-xs text-gray-500 line-clamp-2 mt-0.5">
                          {menu.deskripsi}
                        </p>
                      </div>

                      <div className="flex items-center justify-between pt-2">
                        <div>
                          <span className="font-extrabold text-sm text-maroon">
                            {formatRupiah(menu.harga)}
                          </span>
                          {menu.harga_coret && (
                            <span className="text-[11px] text-gray-400 line-through ml-1.5">
                              {formatRupiah(menu.harga_coret)}
                            </span>
                          )}
                        </div>
                        {!habis && (
                          <span className="w-7 h-7 rounded-lg bg-maroon text-white flex items-center justify-center shadow-xs">
                            <Plus className="w-4 h-4" />
                          </span>
                        )}
                      </div>
                    </div>
                  </div>
                )
              })}
            </div>
          )}
        </section>
      </main>

      {/* Floating Cart Bar */}
      {totalItems > 0 && (
        <div className="fixed bottom-4 inset-x-0 z-40 px-4">
          <button
            type="button"
            onClick={() => setShowCart(true)}
            className="max-w-3xl mx-auto w-full py-3.5 px-5 rounded-2xl bg-maroon hover:bg-maroon-dark text-white shadow-xl flex items-center justify-between transition cursor-pointer"
          >
            <div className="flex items-center gap-3">
              <span className="px-2.5 py-1 rounded-lg bg-white/20 text-xs font-extrabold">
                {totalItems} Item
              </span>
              <span className="text-sm font-bold">Lihat Keranjang</span>
            </div>
            <span className="text-base font-extrabold">
              {formatRupiah(totalCartHarga)}
            </span>
          </button>
        </div>
      )}

      {/* Modals */}
      {selectedMenu && (
        <MenuModal
          menu={selectedMenu}
          onClose={() => setSelectedMenu(null)}
          onAddToCart={handleAddToCart}
        />
      )}

      {showCart && (
        <CartDrawer
          items={cart}
          onClose={() => setShowCart(false)}
          onUpdateQty={handleUpdateQty}
          onRemove={handleRemoveCart}
          onCheckout={() => {
            setShowCart(false)
            setShowCheckout(true)
          }}
        />
      )}

      {showCheckout && (
        <CheckoutModal
          items={cart}
          initialTipe={selectedTipe}
          user={user}
          profile={profile}
          onOpenAuth={() => setShowAuth(true)}
          onClose={() => setShowCheckout(false)}
          onOrderSuccess={handleOrderSuccess}
        />
      )}

      {showAuth && (
        <AuthDeliveryModal
          onClose={() => setShowAuth(false)}
          onSuccess={(loggedUser) => setUser(loggedUser)}
        />
      )}

      {showTracking && trackingCode && (
        <OrderStatusModal
          kodePesanan={trackingCode}
          onClose={() => setShowTracking(false)}
        />
      )}
    </div>
  )
}
