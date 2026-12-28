-- BOLUM 1
-- Motorun butun komutlari: src/Unloved/Systems/Story/Story.cpp icinde COMMANDS listesi.
-- Yerler harita editorundeki koordinatlar. Yon: 0 = -z, 90 = -x, 180 = +z, 270 = +x.
-- Degisiklikten sonra ESC > BASTAN BASLA yeter, oyunu kapatmaya gerek yok.

local ZEMIN, UST, CATI = 31.4, 34.025, 36.65

-- Kurbanlar: tip (0 kel, 1 uzun sacli), yer, yon
local KURBANLAR = {
    { 1, 21, 34.025, 29.3, 180 },        -- Yatak odasi
    { 0, 22.6, 34.025, 26.4, 90 },         -- Yatak odasi
    { 1, 29.6, 36.65, 30.4, 90 },        -- Cati
    { 0, 32.6, 34.025, 34.4, 0 },          -- Kitaplik
    { 1, 20.6, 31.4, 29.1, 0 },          -- Salon
    { 0, 33.4, 31.4, 27.6, 270 },       -- Mutfak
    { 0, 38.4, 31.4, 33.6, 90 },         -- Calisma odasi
    { 0, 21.0, 29.25, 27.2, 90 },        -- Bodrum
    { 1, 38.55, 34.025, 28.55, 90 },     -- Kirmizi odada masada oturan, hep sonuncu
}

-- Katilin dolastigi yerler. Kapisi kilitli olanlara giremez.
local DEVRIYE = {   -- Hepsinin ortasi bos olmali: esyanin icine konan nokta adami orada tutar
    19.6, 34.025, 32,  23.4, 34.025, 32,  27.6, 34.025, 32,  33.2, 34.025, 32,  33.4, 34.025, 27.4,   -- Ust koridor
    28.3, 34.025, 38.7,  23.6, 34.025, 39.2,  18.8, 34.025, 37.6,  19.6, 34.025, 35.1,  21.4, 34.025, 34.2,   -- Arka koridor, hasta odasi
    35.2, 34.025, 33.6,  30.3, 34.025, 29,  21.4, 34.025, 29.2,  36.2, 34.025, 28.4,  32, 34.025, 34.4,  32.6, 34.025, 38,  36.4, 34.025, 37.2,
    20, 31.4, 32,  26, 31.4, 32,  30.75, 31.4, 34.6,  36.4, 31.4, 36.25,  32, 31.4, 36.4,            -- Alt koridor
    20.9, 31.4, 33.8,                                                                                -- Kesme odasi
    22.2, 31.4, 29,  19.6, 31.4, 28.8,  29.6, 31.4, 29.6,  28.6, 31.4, 25.4,  33, 31.4, 25.2,  38.2, 31.4, 27.8,   -- Salon, yemek, mutfak
    33.6, 31.4, 32.2,  38.4, 31.4, 32.6,  38.4, 31.4, 30.4,  28.8, 31.4, 34.2,  28.8, 31.4, 37.6,  32.2, 31.4, 38.6,  36.2, 31.4, 38.4,
}
local CATI_DEVRIYE = { 27, 36.65, 32.2,  31.2, 36.65, 30.8,  35.6, 36.65, 32.2 }   -- Kafes acilinca buralara da cikar
DELIKLER = {   -- Duvardaki delikler: ortasi, icine bakilan yon. Sigmaz ama diz cokup bakar.
    28.45, 34.025, 29.7, 90,  26.45, 34.025, 33.39, 90,  22.65, 34.025, 36.87, 90,  26.45, 31.4, 37.5, 90,
    28.45, 34.025, 29.7, 270,  26.45, 34.025, 33.39, 270,  22.65, 34.025, 36.87, 270,
}
local KOVALAMA, KACIS_PAYI = 9.5, 0.75 -- Kesme odasinda bizi gorunce: hizi, kacmak icin kalan saniye
-- Adam vurulunca olmez, bayilir. Hali hem evdeki olulerle hem onu yere sermemizle degisir:
--   1. ip. Ilk bayilmasi uzun surer, ogutucuye suruklenebilir sanirsin. Tam makinenin onunde uyanir: her zaman.
--   2. balta. olu kadar kisi olunce ya da o tuzaktan sonra. Artik cok kisa bayilir, bayiltmak da cok daha zor.
--   3. keci. olu kadar kisi olunce ya da tuzaktan sonra bir kere daha bayiltilinca. Kilere yuruyup salteri indirir.
-- Gercekten oldugu tek yer catidaki ogutucu, onun elektrigi de Ev Sahibinde: dort sigorta takilmadan calismaz (OYUNLAR).
-- guc: bayiltmak icin gereken hasar (tam isabet 168, 7 metreden 30 kadar). sert: mermiden ne kadar cabuk toparlanir (0 - 0.9)
-- gez, kos: hizi (sen yururken 4.25, kosarken 6.5). firlat: kac saniyede bir esya atar, acisi
-- avlar: kac saniyede bir evdekilerden birinin pesine duser. fisek: o hale gelince eve eklenen fisek
local ASAMALAR = {
    { olu = 0, guc = 420, sert = 0.50, gez = 1.2, kos = 3.9, gorus = 0.6, duyma = 0.6, sabir = 0.5, vahset = 0, kor = 0 },
    { olu = 2, guc = 560, sert = 0.70, gez = 1.5, kos = 4.5, gorus = 0.65, duyma = 0.7, sabir = 0.6, vahset = 0.45, kor = 0.15,
      balta = true, firlat = 8, aci = 14, avlar = 75, fisek = 6 },
    { olu = 5, guc = 640, sert = 0.80, gez = 1.8, kos = 5.1, gorus = 0.8, duyma = 0.8, sabir = 0.7, vahset = 1, kor = 0.8,
      balta = true, keci = true, firlat = 5, aci = 18, avlar = 50, fisek = 8 },
}
BAYGIN = { 80, 45, 30, 22 }      -- Kacinci bayilmasinda kac saniye yatar. Tuzaktan sonra hep sonuncusu
BAYGIN_SON = 30                  -- Son oyunda: onu ogutucunun yaninda bayiltmaya yeter
TUZAK_GUCU = 1.35                -- Tuzaktan sonra bayiltmak ne kadar zorlasir
ISIK_RAHAT = 45                  -- Isik gelince kac saniye sonra yine salteri indirmeye gider
kandirdi = false                 -- Ogutucunun onunde uyandi
FISEK_ODUL = 4             -- Kolla oldurulen her kisi icin makinenin verdigi fisek
local OYUN_SURE = 60             -- Kirmizi odadaki oyunun suresi
local AV_GUCU = 30               -- Oldurdugu her kisi onu ne kadar guclendirir
local FISEK_SILAHTA, FISEK_MAHZEN, FISEK_DEPO = 4, 6, 4   -- Evdeki butun fisekler
local SISE_BOY = 0.175            -- Sisenin tutma yerinin tabandan yuksekligi
local SISE_POLIS = 2              -- Polis gelince eline gecen molotof
local FISEK_POLIS = 10           -- Polis gelince eline gecen
-- Adamin nefesi: ne yaptigina gore ne kadar yuksek, ne kadar hizli. Kac metreden duyulur
local NEFES = { devriye = { 0.055, 0.9 }, supheli = { 0.03, 0.85 }, ariyor = { 0.07, 1.0 }, kovaliyor = { 0.12, 1.15 } }
local NEFES_MENZIL = 5
local KALP = 0.7                 -- Kendi kalbimizin en yuksek hali
-- gorus, duyma, sabir (yukarida): 1 = cok zor, 0.3 = cok kolay

local kurbanlar = {}
local adam = nil
local asama = 1                  -- Kacinci hali
local fark = 0                   -- Kac kere bayilip kalkti
bagli = nil                -- Kirmizi odadaki adam
kurtuldu = {}              -- Tasmasini actiklarim
kurtulan, yardim = 0, 0    -- Kac kisi, kacinin yardim hakki duruyor
evin_aldigi = 0            -- Tasmasi sikilanlar: ne benim ne onun
son_oyun = false           -- Herkes ya oldu ya kurtuldu: makinenin elektrigi geldi
local onun_avi = 0               -- Evdekilerden kacini o oldurdu
local pompali_bulundu = false
local yakalaniyor = false
local gidiyor = false
local boguluyor = false
local ANAHTAR_BOY, PARCA_BOY = 3, 1.6   -- Yerdeki anahtarlarla sekiller ne kadar buyuk
local HAK = 3                    -- Kacinci yakalanista kotu son gelir
local hak = HAK
local KORKU_UZAK, KORKU_YAKIN = 4.5, 1.5   -- Adam bu kadar yaklasinca ekran kararmaya baslar / en karanlik olur (metre)
local baslangic = 0
local kalp = nil

-- Yardimcilar ---------------------------------------------------------------

local function kalp_ayarla(seviye)   -- 0 ile 1 arasi: korktukca hem yukselir hem hizlanir
    if not kalp then return end
    ses_seviye(kalp, KALP * (0.3 + 0.7 * seviye))
    ses_hiz(kalp, 1.05 + 0.5 * seviye)
end

local function kalp_baslat(seviye)
    if not kalp then kalp = ses_dongu("kalp.wav", 0) end
    kalp_ayarla(seviye)
end

local function kalp_durdur(sure)
    if kalp then ses_kapat(kalp, sure or 2) kalp = nil end
end

-- Evdekilerin gidebilecegi yerler: adamin yollarindan ayni katta ve yakin olanlar, kesme odasi haric
local function gezi_yerleri(x, y, z)
    local yerler = { x, y, z }
    for _, liste in ipairs({ DEVRIYE, CATI_DEVRIYE }) do
        for i = 1, #liste, 3 do
            local a, b, c = liste[i], liste[i + 1], liste[i + 2]
            local kesme = b < UST - 0.7 and a < 24 and c > 33
            if math.abs(b - y) < 0.8 and not kesme and math.sqrt((a - x) ^ 2 + (c - z) ^ 2) < 11 then
                for _, s in ipairs({ a, b, c }) do yerler[#yerler + 1] = s end
            end
        end
    end
    return yerler
end

-- Bizi gorup bagiranlar: adam yasiyorsa sese gelir
local function cigliklari_izle()
    local sozler = { "- BURADA! BURADA BIRI VAR!", "- YARDIM ET! BURAYA GEL!", "- IMDAT! BENI OLDURECEK!", "- BURADA! CABUK!" }
    local son, anlatti = -10, false
    while not gidiyor do
        for _, kisi in ipairs(kurbanlar) do
            local durum, gecen = npc_durum(kisi)
            if gecen and gecen < 0.4 and durum ~= "olu" and zaman() - son > 5 and not yakalaniyor then
                local x, y, z = npc_konum(kisi)
                local a, b, c = oyuncu()
                if math.sqrt((a - x) ^ 2 + ((b - y) * 2) ^ 2 + (c - z) ^ 2) < 16 then
                    son = zaman()
                    yazi(sozler[math.random(#sozler)], 2)
                    if not anlatti and npc_yasiyor(adam) then
                        anlatti = true
                        paralel(function() bekle(2.2) yazi("Bagirdi! O duyduysa buraya gelir.", 3.5) end)
                    end
                end
            end
        end
        bekle(0.1)
    end
end

-- Arkadasin modeli, sag elinde bogma ipi
local function katil(x, y, z, yon)
    local k = canavar(x, y, z, yon, "Katil")
    ip_ver(k)
    return k
end

-- Ipi iki eliyle gerer, basimizdan gecirip bogazimizi sikar. Karanlikta biter.
local function iple_bog()
    boguluyor = true
    kontrol(false)
    silahlari_al()
    kalp_baslat(1)
    bogazla(adam)
    local izle = true
    paralel(function()
        while izle do
            local ax, ay, az = npc_konum(adam)
            bak(ax, ay + 1.58, az, 14)
            bekle()
        end
    end)
    local px, py, pz = oyuncu()
    isik_koy("Yuz isigi", px, py + 2.05, pz)
    isik("Yuz isigi", 0.9)
    ses("ip_gerilme.wav", 1.0)
    bekle(0.5)
    ses("hirilti.wav", 0.8)
    bekle(0.42)
    ses("bogulma.wav", 1.0)          -- Ip artik boyunda
    ses("ip_gerilme.wav", 0.6, 0.7)
    salla(0.35, 0.5)
    durus(-0.05, 0, -5, 0.25)
    bekle(0.5)
    karart(0.4, 0.5)
    bekle(0.7)
    salla(0.18, 0.7)
    karart(0.1, 0.4)
    durus(-0.16, 7, -8, 0.8)
    bekle(0.8)
    ses("ip_gerilme.wav", 0.5, 0.6)
    karart(0.6, 0.6)
    bekle(0.7)
    karart(0.25, 0.45)
    durus(-0.5, -6, -10, 1.3)        -- Dizlerin bagi cozulur
    bekle(0.9)
    karart(1, 1.1)
    bekle(1.5)
    izle = false
    bekle(0.1)
    bak()
    isik("Yuz isigi", 0)
end

-- Artik ip kullanmaz: balta iner. Bacaklari yoksa bileklerimizden ceker.
local function baltayla()
    boguluyor = true
    kontrol(false)
    silahlari_al()
    kalp_baslat(1)
    local yerde, izle = npc_surunuyor(adam), true
    paralel(function()
        while izle do
            local ax, ay, az = npc_konum(adam)
            bak(ax, ay + (yerde and 0.35 or 1.6), az, 14)
            bekle()
        end
    end)
    local px, py, pz = oyuncu()
    isik_koy("Yuz isigi", px, py + (yerde and 1.0 or 2.05), pz)
    isik("Yuz isigi", 0.9)
    ses("hirilti.wav", 0.9, 0.7)
    if yerde then
        bekle(0.35)
        durus(-0.95, 0, -12, 0.35)
        salla(0.4, 0.4)
        ses("darbe.wav", 0.9)
        bekle(0.9)
        ses("bogulma.wav", 0.8)
        karart(1, 1.1)
        bekle(1.3)
    else
        bekle(avci_vur(adam))
        ses("darbe.wav", 1.0)
        ses("GoreSplat.wav", 0.8, 0.85)
        salla(0.55, 0.5)
        izle = false
        durus(-1.3, 62, -10, 0.5)
        karart(1, 0.9)
        bekle(1.4)
    end
    izle = false
    bekle(0.1)
    bak()
    isik("Yuz isigi", 0)
end

local function kalan_kurban()   -- Ne olmus ne kurtulmus olanlar
    local sayi, x, y, z = 0
    for _, kisi in ipairs(kurbanlar) do
        if npc_yasiyor(kisi) and not kurtuldu[kisi] then
            sayi = sayi + 1
            x, y, z = npc_konum(kisi)
        end
    end
    return sayi, y
end

function olu_sayisi()
    local sayi = 0
    for _, kisi in ipairs(kurbanlar) do if not npc_yasiyor(kisi) then sayi = sayi + 1 end end
    return sayi
end

function benim_avim() return olu_sayisi() - onun_avi - evin_aldigi end

function kat_zemini(y) return y > CATI - 0.7 and CATI or y > UST - 0.7 and UST or ZEMIN end

local function kat_adi(y)
    if y > CATI - 0.7 then return "cati katinda" end
    if y > UST - 0.7 then return "ust katta" end
    return "alt katta"
end

-- Ariza yapan isik: birkac kez goz kirpar, sonra istenen guce gelir
local function titret(ad, sure, son)
    local bitis_zamani = zaman() + sure
    while zaman() < bitis_zamani do
        isik(ad, math.random() < 0.5 and 0 or math.random() * 0.8)
        bekle(0.04 + math.random() * 0.09)
    end
    isik(ad, son)
end

-- Kapilar -------------------------------------------------------------------

local KESME_KAPISI = "Banyo kapisi"        -- Koridorun en sonundaki kapi: katilin kesme odasi

local function kapilari_hazirla()
    local sikisik = { "Misafir", "Oyun", "Cocuk" }
    for _, ad in ipairs(sikisik) do kilitle(ad .. " kapisi", nil, "Kapi sikismis, acilmiyor.") end

    kilitle("Kirmizi oda kapisi", "pasli")
    if bolum_noktasi() == "" then kilitle(KESME_KAPISI, nil, "Kilitli. Icerisi igrenc kokuyor.") end
    kilitle("Yatak kapisi", "yatak")
    kilitle("Kitaplik kapisi", "kitaplik")
    kilitle("Calisma kapisi", "calisma")
    kilitle("Mutfak calisma kapisi", "calisma")

    anahtar_adi("pasli", "Pasli anahtar")
    anahtar_adi("yatak", "Yatak odasi anahtari")
    anahtar_adi("kitaplik", "Kitaplik anahtari")
    anahtar_adi("calisma", "Calisma odasi anahtari")
end

local DIS_KAPI = "Kilitlenmis. Kim kilitledi bunu?"

-- 1. Arabayla gelis --------------------------------------------------------

-- Orman yolu: x, y, z. Bir metrede bir nokta
local YOL = {
    { 126.70, 31.000, 43.81 }, { 125.77, 30.999, 44.18 }, { 124.83, 30.999, 44.53 }, { 123.89, 30.999, 44.85 }, { 122.93, 30.999, 45.15 },
    { 121.97, 30.999, 45.41 }, { 120.99, 30.999, 45.64 }, { 120.01, 30.999, 45.81 }, { 119.02, 30.999, 45.94 }, { 118.02, 31.000, 46.00 },
    { 117.02, 30.999, 46.00 }, { 116.02, 30.999, 45.96 }, { 115.03, 30.999, 45.86 }, { 114.03, 30.999, 45.73 }, { 113.05, 30.999, 45.56 },
    { 112.07, 30.999, 45.35 }, { 111.10, 30.999, 45.11 }, { 110.14, 30.999, 44.85 }, { 109.18, 31.000, 44.56 }, { 108.23, 30.999, 44.25 },
    { 107.28, 30.999, 43.92 }, { 106.34, 30.999, 43.57 }, { 105.41, 30.999, 43.22 }, { 104.48, 30.999, 42.85 }, { 103.55, 30.999, 42.48 },
    { 102.63, 30.999, 42.10 }, { 101.70, 30.999, 41.71 }, { 100.78, 30.999, 41.33 }, { 99.86, 30.999, 40.94 }, { 98.95, 30.999, 40.53 },
    { 98.05, 30.999, 40.09 }, { 97.16, 31.000, 39.63 }, { 96.29, 30.999, 39.14 }, { 95.42, 30.999, 38.64 }, { 94.57, 31.000, 38.12 },
    { 93.72, 30.999, 37.60 }, { 92.87, 30.999, 37.07 }, { 92.02, 31.000, 36.53 }, { 91.18, 30.999, 35.99 }, { 90.34, 30.999, 35.46 },
    { 89.49, 31.000, 34.92 }, { 88.65, 30.999, 34.39 }, { 87.79, 31.000, 33.87 }, { 86.93, 30.999, 33.36 }, { 86.06, 31.000, 32.86 },
    { 85.18, 30.999, 32.39 }, { 84.29, 30.999, 31.94 }, { 83.38, 30.999, 31.53 }, { 82.45, 30.999, 31.16 }, { 81.50, 30.999, 30.84 },
    { 80.54, 30.999, 30.57 }, { 79.56, 30.999, 30.35 }, { 78.58, 30.999, 30.17 }, { 77.59, 30.999, 30.03 }, { 76.60, 30.999, 29.94 },
    { 75.60, 30.999, 29.88 }, { 74.60, 30.999, 29.87 }, { 73.60, 30.999, 29.89 }, { 72.60, 30.999, 29.95 }, { 71.60, 31.000, 30.03 },
    { 70.61, 30.999, 30.14 }, { 69.62, 30.999, 30.27 }, { 68.63, 30.999, 30.41 }, { 67.64, 30.999, 30.56 }, { 66.66, 31.000, 30.78 },
    { 65.70, 30.999, 31.06 }, { 64.77, 30.999, 31.41 }, { 63.85, 30.999, 31.80 }, { 62.94, 30.999, 32.22 }, { 62.05, 30.999, 32.67 },
    { 61.16, 31.000, 33.14 }, { 60.27, 30.999, 33.60 }, { 59.38, 31.000, 34.04 }, { 58.46, 30.999, 34.43 }, { 57.51, 31.000, 34.76 },
    { 56.56, 30.999, 35.07 }, { 55.61, 30.999, 35.36 }, { 54.64, 30.999, 35.63 }, { 53.67, 30.999, 35.86 }, { 52.69, 31.000, 36.05 },
    { 51.70, 31.000, 36.21 }, { 50.71, 31.000, 36.33 }, { 49.71, 30.999, 36.41 }, { 48.71, 31.000, 36.45 }, { 47.71, 31.000, 36.45 },
    { 46.71, 31.000, 36.44 }, { 45.71, 30.999, 36.42 }, { 44.71, 30.999, 36.40 }, { 43.71, 31.000, 36.40 },
}
local YOL_SONU = #YOL - 1

-- Yolun d metresindeki yer, yon ve egim. yan: yolun ortasindan ne kadar solda
local function yolda(d, yan)
    d = math.max(0, math.min(YOL_SONU - 0.001, d))
    local i = math.floor(d) + 1
    local a, b, c, t = YOL[i], YOL[i + 1], YOL[math.min(i + 2, #YOL)], d - math.floor(d)
    local x, y, z = a[1] + (b[1] - a[1]) * t, a[2] + (b[2] - a[2]) * t, a[3] + (b[3] - a[3]) * t
    local dx = (b[1] - a[1]) * (1 - t) + (c[1] - b[1]) * t
    local dz = (b[3] - a[3]) * (1 - t) + (c[3] - b[3]) * t
    local boy = math.sqrt(dx * dx + dz * dz)
    dx, dz = dx / boy, dz / boy
    yan = yan or 0
    return x + dz * yan, y, z - dx * yan, math.deg(math.atan(-dx, -dz)), math.deg(math.atan(b[2] - a[2], 1)), dx, dz
end

-- Araclarin olculeri: tekerin yani, yaricapi, onu, arkasi. direksiyon: yeri, egimi. kapilar: parca, mentesenin yeri, kapaliyken acisi
local ARACLAR = {
    ARAC_BUICK = { teker = { 0.82, 0.337, -1.537, 1.307 }, direksiyon = { -0.374, 0.86, -0.411, -24 } },
    ARAC_SWAT = { teker = { 0.99, 0.399, -2.024, 1.489 }, kapilar = {
        { "_KAPI_SOL", -1.002, 1.389, -1.634, 90 }, { "_KAPI_SAG", 1.002, 1.375, -1.634, -90 },
        { "_ARKA_SOL", -0.619, 1.318, 2.598, 90 }, { "_ARKA_SAG", 0.619, 1.368, 2.598, -90 } } },
}
local arac_turu = {}

-- acik: 0 kapali, 1 ardina kadar
local function araba_kapilari(ad, acik)
    for _, k in ipairs(ARACLAR[arac_turu[ad]].kapilar or {}) do nesne_koy(ad .. k[1], k[2], k[3], k[4], k[5] * (1 - acik)) end
end

-- Arabanin parcalari: govde, tekerler, direksiyon, kapilar
local function araba_kur(ad, model, d, yan)
    local x, y, z, yon, egim = yolda(d, yan)
    local arac = ARACLAR[model]
    local tx, ty, on, arka = table.unpack(arac.teker)
    arac_turu[ad] = model
    nesne(ad, model, x, y, z, yon)
    nesne_koy(ad, x, y, z, yon, egim)
    nesne(ad .. " teker 1", model .. "_TEKER_SOL", -tx, ty, on, 0, 1, ad)
    nesne(ad .. " teker 2", model .. "_TEKER_SAG", tx, ty, on, 0, 1, ad)
    nesne(ad .. " teker 3", model .. "_TEKER_SOL", -tx, ty, arka, 0, 1, ad)
    nesne(ad .. " teker 4", model .. "_TEKER_SAG", tx, ty, arka, 0, 1, ad)
    if arac.direksiyon then nesne(ad .. " direksiyon", model .. "_DIREKSIYON", arac.direksiyon[1], arac.direksiyon[2], arac.direksiyon[3], 0, 1, ad) end
    for _, k in ipairs(arac.kapilar or {}) do nesne(ad .. k[1], model .. k[1], k[2], k[3], k[4], k[5], 1, ad) end
end

local function araba_sur(ad, d, yan, sallanti, gidiyor)
    local x, y, z, yon, egim, dx, dz = yolda(d, yan)
    local _, _, _, ilerisi = yolda(d + (gidiyor and -4 or 4), yan)
    if gidiyor then yon, egim, dx, dz, ilerisi = yon + 180, -egim, -dx, -dz, ilerisi + 180 end
    local direksiyon = (ilerisi - yon + 180) % 360 - 180
    local arac = ARACLAR[arac_turu[ad]]
    local tx, ty, on, arka = table.unpack(arac.teker)
    local t = zaman()
    local hop = sallanti * (math.sin(t * 13.1) * 0.5 + math.sin(t * 21.7 + 1) * 0.35 + math.sin(t * 7.3) * 0.5)
    nesne_koy(ad, x, y + hop * 0.012, z, yon, egim + hop * 0.25, sallanti * math.sin(t * 9.4) * 0.35)
    local donus = -math.deg((gidiyor and -d or d) / ty)
    nesne_koy(ad .. " teker 1", -tx, ty, on, direksiyon, donus)
    nesne_koy(ad .. " teker 2", tx, ty, on, direksiyon, donus)
    nesne_koy(ad .. " teker 3", -tx, ty, arka, 0, donus)
    nesne_koy(ad .. " teker 4", tx, ty, arka, 0, donus)
    if arac.direksiyon then
        local yan_, yukari, one, yatik = table.unpack(arac.direksiyon)
        nesne_koy(ad .. " direksiyon", yan_, yukari, one, 0, yatik, direksiyon * 7)
    end
    return x, y, z, dx, dz
end

local ARABA = "ARAC_BUICK"        -- Bizim adamin arabasi: 1970 Buick GSX
local SURUCU = { -0.374, 1.1, 0.1 }   -- Icinde gozunun yeri
local ARABA_YERI = YOL_SONU - 4.5 -- Yolun kacinci metresinde duruyor

local function araba_park()
    araba_kur("araba", ARABA, ARABA_YERI)
    local x, y, z, yon = araba_sur("araba", ARABA_YERI, 0, 0)
    local _, _, _, yaw = yolda(ARABA_YERI)
    engel(x, y + 0.72, z, 1.9, 1.4, 5.1, yaw)
end

local isiklar_var = false
local function araba_isiklari()
    if isiklar_var then return end
    isiklar_var = true
    for i = 1, 2 do isik_ekle("Far " .. i, 0, 0, 0, 1, 0.86, 0.62, 15, 3.2) end
    isik_ekle("Gosterge", 0, 0, 0, 0.25, 0.9, 0.45, 1.1, 0.35)
end

local function isiklari_tasi(x, y, z, dx, dz)
    for i = 1, 2 do
        local yana = i == 1 and 0.73 or -0.73
        isik_koy("Far " .. i, x + dx * 3.35 + dz * yana, y + 0.72, z + dz * 3.35 - dx * yana)
    end
    isik_koy("Gosterge", x + dx * 0.54 + dz * 0.37, y + 1.0, z + dz * 0.54 - dx * 0.37)
end

-- Gerilim muzigi. audio klasorune gerilim.mp3 (ogg, flac, wav) konursa giriste o calar, yoksa muzik_giris.
local gerilim = nil
local function gerilim_kis(sure)
    if gerilim then ses_kapat(gerilim, sure) gerilim = nil end
end

local function gelis()
    karart(1)
    kontrol(false)
    gerilim = muzik("gerilim", 0.45, 5) or muzik("muzik_giris", 0.65, 4)
    kilitle("Dis kapisi", nil, "Kilitli.")
    araba_kur("araba", ARABA, 0)
    kamera_bagla("araba", SURUCU[1], SURUCU[2], SURUCU[3], 0, 100, 32)
    araba_isiklari()

    local yol_sesi, motor = ses_dongu("araba_ici.wav", 0), ses_dongu("araba_rolanti.wav", 0)
    local d, hiz, once, durdu = 0, 10.5, zaman(), nil
    paralel(function()
        bekle(0.8)
        baslik("BOLUM 1", "ILK GECE", 4.5)
        karart(0, 2.5)
        bekle(5)
        yazi("Adres burasi olmali. Ormanin sonunda tek ev.", 3.5)
        bekle(4.2)
        yazi("Ilk gecem. Bu evdeki herkes olecek.", 3.5)
    end)

    while true do
        local simdi = zaman()
        local gecen = simdi - once
        once = simdi
        hiz = math.min(10.5, math.sqrt(math.max(0, 2 * 1.9 * (ARABA_YERI - d))) + 0.12)
        d = math.min(ARABA_YERI, d + hiz * gecen)
        if basildi(" ") then d = ARABA_YERI end
        local x, y, z, dx, dz = araba_sur("araba", d, 0, hiz / 10.5)
        isiklari_tasi(x, y, z, dx, dz)
        isik("Far", math.min(1, 0.3 + (ARABA_YERI - d) / 30))
        ses_seviye(yol_sesi, math.min(1, hiz / 9) * 0.55)
        ses_seviye(motor, 0.1 + (1 - hiz / 10.5) * 0.3)
        if d >= ARABA_YERI then break end
        bekle()
    end

    karart(0, 0.5)
    ses_kapat(yol_sesi, 0.2)
    ses("el_freni.wav", 0.7)
    bekle(1.4)
    ses_kapat(motor, 0.35)
    bekle(0.15)
    isik("Far", 0)                       -- Kontak kapandi: farlar da soner
    isik("Gosterge", 0)
    bekle(1.35)
    gorev("E  -  Arabadan in")
    while not basildi("E") do bekle() end
    gorev()
    ses("araba_kapi.wav", 0.9)
    karart(1, 0.3)
    bekle(0.75)

    kamera_birak()
    araba_park()
    local x, y, z, yon, _, dx, dz = yolda(ARABA_YERI)
    oyuncu_koy(x + dz * 1.65 + dx * 0.4, y, z - dx * 1.65 + dz * 0.4, yon, 0)
    kontrol(true)
    silah_ver("Knife")
    bekle(0.2)
    ses("araba_kapi_kapat.wav", 0.8)
    karart(0, 0.7)
end

-- Kilidi elle acmak: anahtar deliginin yeri, ona bakilan yon, zorluk 0 - 1
local function maymuncukla(x, y, z, yon, zorluk)
    local ileri_x, ileri_z = -math.sin(math.rad(yon)), -math.cos(math.rad(yon))
    isik_ekle("Kilit isigi", x - ileri_x * 0.34 + ileri_z * 0.16, y + 0.2, z - ileri_z * 0.34 - ileri_x * 0.16, 1, 0.84, 0.62, 2.2, 1.5)
    isik("Kilit isigi", 0)
    while true do
        nokta("kilit", "Kilidi maymuncukla ac", x, y, z, 3)
        while not kullanildi("kilit") do bekle() end
        nokta_sil("kilit")
        isik("Kilit isigi", 1)
        maymuncuk(x, y, z, yon, zorluk)
        while maymuncuk_durum() == "ugrasiyor" do bekle() end
        isik("Kilit isigi", 0)
        if maymuncuk_durum() == "acildi" then return end
    end
end

-- 2. Elektrik: koridorun onunde demir parmaklik var ---------------------------

local PARMAKLIK = { 31.56, 31.4, 36.96 }        -- Kanadin mentesesi
local PANO = { 33.25, 32.85, 39.89, 180 }   -- Yer ve bakilan yon
local BANTLAR = {                           -- Kiler kapisina capraz cekilmis: iki ucu
    { 31.98, 32.2, 36.955, 33.22, 32.33, 36.955 }, { 31.98, 33.06, 36.95, 33.22, 32.92, 36.95 }, { 32, 32.46, 36.945, 33.2, 32.67, 36.945 },
    { 32, 31.95, 36.94, 33.18, 33.32, 36.94 }, { 32.02, 33.34, 36.935, 33.2, 32, 36.935 },
}
local CUKURLAR = { { 31.25, 31.4, 38.3 }, { 38.45, 31.4, 38.15 } }   -- Kiler ve vestiyerdeki

local function kilit_lambasi(yesil)
    nesne("kilit lambasi", yesil and "GATE_LAMP_GREEN" or "GATE_LAMP_RED", 31.648, 32.515, 35.824, 90)
    if yesil then nesne_parla("kilit lambasi", 0.2, 2.2, 0.45) else nesne_parla("kilit lambasi", 2.6, 0.12, 0.06) end
    isik("Parmaklik kirmizi", yesil and 0 or 1)
    isik("Parmaklik yesil", yesil and 1 or 0)
end

-- bitti: daha once acilmis, uyandigi yerden baslayinca
local function giris_odalari(bitti)
    local x, y, z = table.unpack(PARMAKLIK)
    nesne("parmaklik", "GATE_LEAF", x, y, z, bitti and 178 or 90)
    kilit_lambasi(bitti)
    pano("pano", PANO[1], PANO[2], PANO[3], PANO[4], 5, bitti)
    nesne("tabela", "TABELA_GERILIM", 33.62, 32.92, 36.985, 180, 1)
    nesne_koy("tabela", 33.62, 32.92, 36.985, 180, 0, 3)
    isik("Pano isigi", 0)
    if bitti then
        nesne("sigorta", "PANO_SIGORTA", PANO[1], PANO[2], PANO[3], PANO[4])
        return
    end
    engel(x, y + 1.05, z - 0.5, 0.08, 2.1, 1.02, 0, "parmaklik")
    for i, b in ipairs(BANTLAR) do bant("bant " .. i, b[1], b[2], b[3], b[4], b[5], b[6], 180, 0.052) end
    for i, c in ipairs(CUKURLAR) do
        nesne("kapak " .. i, "TAHTA_KAPAK", c[1], c[2], c[3], i == 1 and 0 or 180)
        engel(c[1], c[2] + 0.015, c[3], 1.5, 0.06, 2.0, 0, "kapak " .. i)
    end
    kilitle("Kiler kapisi", nil, "Kapiyi boydan boya bantlamislar. Bicakla kesebilirim.")
    anahtar_adi("sigorta", "Sigorta")
    anahtar("sigorta", "Sigorta", 39.32, 32.7, 38.86, 25, false, "SIGORTA", PARCA_BOY)
end

local function cukurlari_ac()
    for i = 1, #CUKURLAR do
        nesne_sil("kapak " .. i)
        engel_sil("kapak " .. i)
    end
end

local function bantlari_kes()
    local kalan_bant = #BANTLAR
    while kalan_bant > 0 do
        bekle(0.05)
        local simdi = 0
        for i = 1, #BANTLAR do if not bant_kesildi("bant " .. i) then simdi = simdi + 1 end end
        if simdi ~= kalan_bant then
            kalan_bant = simdi
            if kalan_bant > 0 then gorev("Bantlari bicakla kes: " .. #BANTLAR - kalan_bant .. "/" .. #BANTLAR) end
        end
    end
    gorev("Bantli odaya gir")
    kilit_ac("Kiler kapisi")
    bekle(0.35)
    kapi_ac("Kiler kapisi")
end

local function panoyu_tamir_et()
    local x, y, z, yon = table.unpack(PANO)
    while not alanda(30, 37.1, 34.4, 39.9, ZEMIN) do bekle(0.1) end
    if not alindi("sigorta") then yazi("Elektrik panosu. Bir sigortasi eksik.", 3.5) end
    nokta("pano", "Elektrik panosuna bak", x, y, z - 0.12, 6)
    while true do
        if not alindi("sigorta") then gorev("Eksik sigortayi bul: giristeki diger oda") else gorev("Panoyu tamir et") end
        if kullanildi("pano") then
            if alindi("sigorta") then break end
            yazi("Kablolar kopmus, bir sigorta da yok. Giristeki diger odaya bakmaliyim.", 4)
        end
        bekle(0.05)
    end
    nesne("sigorta", "PANO_SIGORTA", x, y, z, yon)
    ses("Wire_Connect.wav", 1.0, 0.7)
    yazi("Sigorta tamam. Kablolari kagittaki numaralara takmaliyim.", 5)

    local vizilti = ses_dongu("trafo.wav", 0.06)
    while true do
        nokta_sil("pano")
        gorev()
        isik("Pano isigi", 1)
        local _, onceki = pano_durum("pano")
        pano_ugras("pano")
        while pano_durum("pano") == "ugrasiyor" do
            local _, hata = pano_durum("pano")
            if hata ~= onceki then -- Carpinca isiklar gider gelir
                onceki = hata
                paralel(function()
                    isik("Kiler lamba", 0) isik("Pano isigi", 0.15)
                    bekle(0.3)
                    isik("Pano isigi", 1)
                    titret("Kiler lamba", 0.6, 0.45)
                end)
            end
            bekle()
        end
        if pano_durum("pano") == "bitti" then break end
        isik("Pano isigi", 0)
        gorev("Panoyu tamir et")
        nokta("pano", "Panoya devam et", x, y, z - 0.12, 6)
        while not kullanildi("pano") do bekle() end
    end
    return vizilti
end

local function parmakligi_ac()
    local x, y, z = table.unpack(PARMAKLIK)
    kilit_lambasi(true)
    ses_yer("kapi_otomatik.wav", x + 0.1, y + 1.05, z - 1.05, 1.0)
    bekle(0.75)
    engel_sil("parmaklik")
    ses_yer("parmaklik_acil.wav", x, y + 1.0, z - 0.5, 1.0)
    local basladi, SURE = zaman(), 2.1
    while true do
        local t = math.min(1, (zaman() - basladi) / SURE)
        local a = 1 - (1 - t) ^ 2.2
        nesne_koy("parmaklik", x, y, z, 90 + 88 * a + math.sin(t * 26) * 0.5 * (1 - t))
        if t >= 1 then break end
        bekle()
    end
    salla(0.05, 0.2)
end

-- Katil giris araliginda bir cesedin ayaklarindan tutmus bekler, gorununce surukler
local ceset
local function ceset_hazirla()
    ceset = npc(1, 30.72, 31.4, 33.95, 180)
    npc_oldur(ceset, 0, 1.6)
    adam = katil(30.72, 31.4, 33.3, 180)
    surukle(adam, ceset, {}, 0.7)
    kan_lekesi(30.7, 31.41, 34.5, 0.9)
end

local function elektrik()
    local kesildi = false
    paralel(function() -- Giristeki tek lamba can cekisir
        while not kesildi do
            bekle(4 + math.random() * 7)
            if not kesildi then titret("Koridor lamba 3", 0.35, 0.95) end
        end
    end)
    paralel(function()
        while not alanda(31.5, 35.4, 33.4, 37.1, ZEMIN) and not kesildi do bekle(0.1) end
        if not kesildi then
            yazi("Demir parmaklik. Elektrikli bir kilidi var, elektrik gelmeden acilmaz.", 4.5)
            gorev("Parmakligi acmanin yolunu bul: bantli kapiya bak")
        end
    end)
    bantlari_kes()
    kesildi = true
    local vizilti = panoyu_tamir_et()

    -- Elektrik gelir: isiklar pano odasindan koridora dogru sirayla yanar
    ses_seviye(vizilti, 0.3)
    isik("Pano isigi", 0.6)
    ses_yer("ampul.wav", 32.2, 33.4, 38.5, 1.0)
    titret("Kiler lamba", 0.5, 1.3)
    ses_yer("ampul.wav", 35.2, 33.4, 36.25, 1.0)
    titret("Koridor lamba 3", 0.45, 1.1)
    paralel(function()
        titret("Koridor lamba 2", 0.5, 0.9)
        titret("Koridor", 0.4, 0.9)
    end)
    yazi("Elektrik geldi.", 2.5)
    ceset_hazirla()
    parmakligi_ac()
    ses_yer("ceset_dusme.wav", 30.7, 31.6, 33.6, 1.0)
    gorev("Koridora gec")
    paralel(function()
        while alanda(30, 37.1, 34.4, 39.9, ZEMIN) do bekle(0.2) end
        ses_kapat(vizilti, 2)
    end)
end

local function giris()
    silahlari_al()
    giris_odalari(false)
    isik("Koridor", 0)
    isik("Koridor lamba 3", 0.95)
    isik("Kiler lamba", 0.45)
    isik("Ust koridor", 0.6)
    gelis()

    gorev("Eve gir")
    bekle(1.2)
    yazi("Kapi kilitlidir. Maymuncuk yanimda.", 3.5)
    maymuncukla(40.034, 32.516, 36.598, 90, 0.35)
    kilit_ac("Dis kapisi")
    kapi_ac("Dis kapisi")
    yazi("Cocuk oyuncagi.", 2.5)

    -- Icerideyiz: kapi arkadan kapanir
    while not alanda(31.6, 35.4, 38.6, 37.1, ZEMIN) do bekle(0.1) end
    kapi_ac("Dis kapisi", false)
    kilitle("Dis kapisi", nil, DIS_KAPI)
    gerilim_kis(3)                       -- Kapi kapanir, muzik susar: ev fazla sessiz
    isik("Far", 0)
    gorev("Eve bak")
    bekle(1.2)
    yazi("Fazla sessiz...", 2.5)
    elektrik()
    gorev("O ses neydi?")
end

-- 3. Katil -----------------------------------------------------------

local MASA = { 19.75, 32.167, 34.95 }

-- Kancalar, kan, sahneden sonra da masadaki balta
local function kesme_odasi(balta)
    nesne("kesme kancasi 1", "ET_KANCASI_1", 18.75, 33.8, 34.0, 40)
    nesne("kesme kancasi 2", "ET_KANCASI_2", 21.25, 33.8, 35.7, 200)
    nesne("kesme kancasi 3", "ET_KANCASI_1", 18.95, 33.8, 35.9, 110)
    for _, k in ipairs({ { 19.9, 34.1, 1.0 }, { 20.7, 35.7, 1.2 }, { 19.2, 35.9, 0.9 }, { 21.2, 34.4, 0.8 }, { 20.3, 33.3, 0.7 }, { 18.8, 33.9, 0.6 } }) do
        kan_lekesi(k[1], 31.42, k[2], k[3])
    end
    if not balta then return end
    nesne("balta", "PH_wooden_axe", 20.35, MASA[2] + 0.17, MASA[3] + 0.42, 0)
    nesne_koy("balta", 20.35, MASA[2] + 0.17, MASA[3] + 0.42, 0, -84, 0)
    nesne("kesik bacak", "KESIK_BACAK_SOL", 18.75, 31.4 + 0.42, 33.55, 0)
    nesne_koy("kesik bacak", 18.75, 31.4 + 0.75, 33.62, 25, -72, 0)
    kan_lekesi(MASA[1] + 0.3, MASA[2] + 0.01, MASA[3], 0.7)
end

-- Baltanin her vurusunda ses. Kapi kapaliyken bogulur.
local kapi_kapali = true
local function balta_sesleri()
    local vurus = 0
    while adam and ceset do
        local yeni = dograyor(adam)
        if yeni > vurus then
            vurus = yeni
            local guc = kapi_kapali and 1.9 or 1.0   -- Kapi sesin cogunu yutar
            ses_yer("darbe.wav", MASA[1], MASA[2], MASA[3], guc, 0.62 + math.random() * 0.08)
            ses_yer("GoreSplat.wav", MASA[1], MASA[2], MASA[3], guc * 0.8, 0.75 + math.random() * 0.15)
            if not kapi_kapali then salla(0.05, 0.15) end
        end
        bekle()
    end
end

local function baskin()
    -- Parmaklik acilir: katil iki adim otede, sirti koridora donuk, bir cesedi surukluyor
    kesme_odasi()
    isik("Banyo", 0)
    while not alanda(30, 34.2, 32.9, 37.1, ZEMIN) do bekle(0.05) end
    isik("Koridor lamba 3", 0.9)
    isik("Koridor lamba 2", 1.3)
    isik("Koridor lamba 1", 1.2)
    local surtunme = ses_dongu("surukleme.wav", 1.0)
    ses_takip(surtunme, adam, 1.0, 16, 0.2)
    yaklasma(adam, 3.1, 6.5)             -- Ona yetisemeyiz: yaklastikca adimlar agirlasir
    surukle(adam, ceset, { 30.5, 31.4, 32.6,  29.4, 31.4, 32.05,  28.1, 31.4, 31.8,  26.6, 31.4, 31.8,
        25.2, 31.4, 32.15,  23.2, 31.4, 32.1,  21.3, 31.4, 31.85,  20.35, 31.4, 32.2,  20.25, 31.4, 33.2,
        20.95, 31.4, 33.95,  21.2, 31.4, 35.3 }, 1.05)
    paralel(function() titret("Koridor lamba 3", 1.1, 0.8) end)
    isik("Yuz isigi", 0.55)
    bekle(0.9)
    ses("korku.wav", 0.4, 0.9)
    gerilim = muzik("muzik_sahne", 1.0, 4)
    gorev("Sessizce izle")

    -- Koridorun en sonundaki kapiya kadar goturur
    local sinir, acildi = zaman() + 45, false
    local px, py, pz, ax, ay, az
    while true do
        px, py, pz = oyuncu()
        ax, ay, az = npc_konum(adam)
        local uzak = math.max(math.sqrt((px - ax) ^ 2 + (pz - az) ^ 2), 0.1)
        isik_koy("Yuz isigi", ax + (px - ax) / uzak * 0.9, 33.45, az + (pz - az) / uzak * 0.9)   -- Los bir isik onunla gelir
        if not acildi and ax < 23.4 then
            acildi = true
            kilit_ac(KESME_KAPISI)
            kapi_ac(KESME_KAPISI, true, 1.2)
        end
        if az > 35.0 and ax < 22 or zaman() > sinir then break end
        bekle()
    end
    ses_kapat(surtunme, 0.15)
    surukle_birak(adam)
    ses_yer("ceset_dusme.wav", ax, ay + 0.3, az, 1.0)
    bekle(0.35)
    kapi_ac(KESME_KAPISI, false, 5)      -- Kapi yuzumuze carpar
    bekle(0.42)
    ses_yer("darbe.wav", 20.2, 32.4, 32.8, 1.0, 0.8)
    salla(0.12, 0.25)
    kilitle(KESME_KAPISI, nil, "Kilitli. Iceriden sesler geliyor...")
    isik("Yuz isigi", 0)
    gorev()
    paralel(function() titret("Koridor lamba 1", 0.7, 0.75) end)

    -- Kapinin ardinda ceset masaya cikar
    npc_sil(ceset)
    ceset = npc(1, 19.3, 31.4, 33.7, 180)
    npc_koy(adam, 20.2, 31.4, 35.74, 0)
    bekle(0.6)
    yatir(ceset, MASA[1] - 0.05, MASA[2], MASA[3] + 0.13, 90)
    ses_yer("ceset_dusme.wav", MASA[1], MASA[2], MASA[3], 0.7, 0.9)
    bekle(1.4)
    kapi_kapali = true
    dogra(adam, ceset)
    paralel(balta_sesleri)
    gorev("Kapidaki sese yaklas")

    -- Birkac vurus sonra, kapinin onundeysek kapi kendiliginden aralanir
    sinir = zaman() + 45
    while zaman() < sinir and not (dograyor(adam) >= 3 and alanda(18.1, 22.6, 31.2, 32.85, ZEMIN)) do bekle(0.05) end
    local geldi = zaman() < sinir
    yaklasma(adam, 2.45, 4.5)
    isik("Banyo lamba", 1.5)
    isik("Yuz isigi", 0.5)
    isik_koy("Yuz isigi", 20.0, 33.3, 34.6)
    kilit_ac(KESME_KAPISI)
    kapi_ac(KESME_KAPISI, true, geldi and 0.75 or 4)
    kapi_kapali = false
    gorev()

    -- Iceriyi izleriz. Fark etmez, isine dalmis
    if geldi then
        kalp_baslat(0.7)
        local izledi, ilk, son = 0, dograyor(adam), zaman()
        bak(MASA[1] + 0.25, 32.5, 35.3, 1.6)
        sinir = zaman() + 28
        while zaman() < sinir do
            local x, _, z, yon = oyuncu()
            local bakis = math.deg(math.atan(-(MASA[1] - x), -(MASA[3] - z)))
            local fark = math.abs((yon - bakis + 180) % 360 - 180)
            local simdi = zaman()
            if fark < 50 and x < 22.4 then izledi = izledi + simdi - son end
            son = simdi
            if zaman() > sinir - 26.4 then bak() end
            if izledi > 7.5 and dograyor(adam) - ilk >= 5 or z > 33.75 then break end
            bekle()
        end
        bak()

        -- Son bir vurus. Balta masada kalir, basi yavasca kalkar: bizi gordu
        dogra(adam)
        sinir = zaman() + 2.5
        while zaman() < sinir do
            local _, durdu = dograyor(adam)
            if durdu then break end
            bekle()
        end
        gerilim_kis(0.4)                 -- Balta durur, her sey susar
        kalp_baslat(1)
        ax, ay, az = npc_konum(adam)
        bekle(0.45)
        bak(ax, ay + 1.55, az, 4)
        bekle(0.5)
        ses("gordu.wav", 1.0)
        bekle(0.35)
        bak()
        bekle(0.75)
    end

    -- Isik gider, geldiginde kapidadir. Korkunc hizli
    gerilim_kis(0.4)
    yaklasma()
    isik("Banyo", 0)
    isik("Yuz isigi", 0)
    ses("Flashlight.wav", 0.9)
    kalp_baslat(1)
    gorev("KAC!")
    bekle(0.35)
    ses("hirilti.wav", 1.0, 1.15)        -- Karanlikta bir an: kacmak icin tek firsat
    bekle(KACIS_PAYI)
    ses_yer("darbe.wav", 20.2, 32.4, 33.2, 1.0, 0.7)
    npc_koy(adam, 20.7, 31.4, 33.95, 20)
    avla(adam, KOVALAMA)
    ses("vurgu.wav", 1.0)
    local takip = muzik("kovala", 0.75)
    isik("Yuz isigi", 0.8)
    paralel(function() titret("Koridor lamba 1", 0.5, 1.3) end)
    paralel(function() titret("Koridor lamba 2", 0.8, 1.2) end)
    salla(0.2, 0.4)
    local basladi = zaman()
    while true do
        px, py, pz = oyuncu()
        ax, ay, az = npc_konum(adam)
        if (px - ax) ^ 2 + (pz - az) ^ 2 < 1.35 ^ 2 then break end
        local ux, uz = px - ax, pz - az
        local boy = math.sqrt(ux * ux + uz * uz)
        isik_koy("Yuz isigi", ax + ux / boy * 0.75, ay + 1.95, az + uz / boy * 0.75)
        if ax > 23.5 then isik("Koridor lamba 1", 0) end   -- Gectigi yer karanlikta kalir
        if ax > 30.2 then isik("Koridor lamba 2", 0) end
        if zaman() - basladi > 7 then -- Kacamak yok
            local _, _, _, yon = oyuncu()
            npc_koy(adam, px + math.sin(math.rad(yon)) * 1.1, py, pz + math.cos(math.rad(yon)) * 1.1, yon)
            break
        end
        bekle()
    end
    gorev()
    ses_kapat(takip, 0.4)
    ses("vurgu.wav", 0.9, 0.85)
    iple_bog()
    silahlari_al()
    bekle(0.8)
    kalp_durdur(1.5)
    npc_sil(adam)
    adam = nil
    kesme_odasi(true)                    -- Oda oyunun geri kalaninda acik kalir
    kapi_ac(KESME_KAPISI, true, 2)
    isik("Banyo lamba", 0.55)
end

-- 4. Kirmizi oda ------------------------------------------------------------

local function saklanma_yerleri()
    -- ad, yazi, bakilan yer, icerideki goz, yon
    local dolaplar = {
        { 38.95, 35.275, 25.24, 38.95, 35.525, 25.25, 180 },  -- Kirmizi oda
        { 36, 35.275, 31.19,   36, 35.525, 31.2,   180 },  -- Dikis odasi
        { 23.26, 35.275, 26.4,   23.25, 35.525, 26.4,   90 },   -- Yatak odasi
        { 34.09, 37.85, 33.75,   34.1, 38.1, 33.75, 270 },  -- Cati
        { 27.09, 32.65, 29.4,   27.1, 32.9, 29.4,   270 },  -- Yemek odasi
        { 39.39, 32.65, 27.55, 39.38, 32.9, 27.55, 90 },   -- Mutfak
    }
    for i, d in ipairs(dolaplar) do saklan("dolap" .. i, "Dolaba saklan", d[1], d[2], d[3], d[4], d[5], d[6], d[7]) end
    saklan("yatak_alti", "Yatagin altina gir", 38.5, 37.1, 30.7, 38.5, 36.86, 30.66, 180, "yatak")
end

-- Ev Sahibi: evdeki butun televizyonlarda ayni yayin ------------------------

TVLER = {   -- Ekranin tipi, yer, yon, boy
    { "A", 39.15, 34.555, 27.25, -60, 1 },              -- Kirmizi oda, masanin yaninda
    { "A", 20.4097, 32.5819, 30.8144, 172.34, 1.15 },    -- Salon
    { "B", 28.0483, 35.2069, 28.46, -78.97, 1 },         -- Misafir odasi
    { "B", 26.088, 34.5514, 34.45, -96.52, 1 },          -- Oyun odasi
}
tv_hal, tv_mesgul = "kapali", false     -- kapali, kar, ev
konusmayi_kes = false

tv_ozel = {}                             -- Biri kendi basina: [sira] = "kar" ya da "ev"
function televizyonlar()
    for i, tv in ipairs(TVLER) do
        local a = math.rad(tv[5])
        isik_ekle("Televizyon " .. i, tv[2] + math.sin(a) * 0.75, tv[3] + 0.32, tv[4] + math.cos(a) * 0.75, 0.6, 0.82, 1, 3.2, 0.9)
    end
    isik("Televizyon", 0)
    local sesler = {}
    while true do
        local kar = math.random(2)
        for i, tv in ipairs(TVLER) do
            local hal = tv_ozel[i] or tv_hal
            if hal == "kapali" then
                if sesler[i] then
                    nesne_sil("tv " .. i)
                    ses_kapat(sesler[i], 0.1)
                    isik("Televizyon " .. i, 0)
                    sesler[i] = nil
                end
            else
                if not sesler[i] then
                    ses_yer("tv_acil.wav", tv[2], tv[3] + 0.2, tv[4], 0.8)
                    sesler[i] = ses_dongu("tv_karinca.wav", 0)
                    ses_koy(sesler[i], tv[2], tv[3] + 0.2, tv[4], 0.3, 9)
                end
                local kare = "TV_KAR_" .. kar
                if hal == "ev" then kare = math.random() < 0.88 and "TV_EV_" .. math.random(2) or "TV_EV_3" end
                local guc = (hal == "ev" and 0.62 or 0.5) * (0.85 + math.random() * 0.3)
                nesne("tv " .. i, kare .. "_" .. tv[1], tv[2], tv[3], tv[4], tv[5], tv[6])
                nesne_parla("tv " .. i, guc, guc, guc)
                isik("Televizyon " .. i, guc * 1.2)
            end
        end
        bekle(0.07)
    end
end

-- Sirayla soyler. Sesi yok, yalniz yazisi
function ev_sahibi(satirlar, gecilir, acik_kalsin)
    while tv_mesgul do bekle(0.1) end
    tv_mesgul, konusmayi_kes = true, false
    if tv_hal ~= "ev" then
        tv_hal = "kar"
        bekle(0.9)
        tv_hal = "ev"
    end
    for _, satir in ipairs(satirlar) do
        if yakalaniyor or gidiyor or konusmayi_kes then break end
        local sure = 1.5 + #satir * 0.062
        yazi("EV SAHIBI:  " .. satir, sure)
        local son = zaman() + sure + 0.2
        while zaman() < son and not konusmayi_kes and not yakalaniyor do
            if gecilir and basildi("F") then konusmayi_kes = true end
            bekle()
        end
    end
    if not acik_kalsin then
        tv_hal = "kar"
        bekle(0.5)
        tv_hal = "kapali"
    end
    tv_mesgul = false
end

-- Tasmalar --------------------------------------------------------------------

function tasma_tak(kisi)
    npc_tak(kisi, "TASMA", "bas")
    npc_tak(kisi, "TASMA_KIRMIZI", "bas", 0, 0, 0, 0, 0, 1, 2.6, 0.12, 0.06)
end

function tasma_cikar(kisi)
    local x, y, z = npc_bas(kisi)
    if x then ses_yer("tasma_acil.wav", x, y - 0.1, z, 1) end
    npc_cikar(kisi, "TASMA")
    npc_cikar(kisi, "TASMA_KIRMIZI")
end

function kurtar(kisi)
    tasma_cikar(kisi)
    kurtuldu[kisi] = true
    kurtulan, yardim = kurtulan + 1, yardim + 1
end

function tasma_isigi(x, y, z) isik_koy("Tasma isigi", x, y, z) end

TESEKKUR = { "- Sagol... Seni duyarsam yardim ederim.", "- Acildi! Artik beni bulamaz. Sana borcluyum.", "- Neden? ...Neyse. Pesine duserse beni bekle.", "- Bitti mi? Gercekten bitti mi? Sagol." }

-- Odalardaki oyunlar ----------------------------------------------------------
-- Evdeki herkes kendi odasinda, Ev Sahibinin bir oyununun icinde bagli oturur. Iki yol var:
--   Kolu cekmek: hemen olur, kayislari acilir, makine fisek verir (bicakla oldurmek vermez). Ana kapi et ister: bicakla kesilip catidaki tartiya tasinir.
--   Her olu katili de buyutur.
--   Oyunu kazanmak: kurtulur, makinesindeki sigorta bizim olur. Bodrumdaki panoya dort sigorta takilinca
--   catidaki ogutucuye elektrik gelir. Katil ancak orada olur.
-- Yanlis yapinca tasma sikilir, ucuncude Ev Sahibi alir.

BODRUM = 29.25
SIGORTA_GEREK = 4            -- Ogutucu kac sigorta ister
PARCA_SINIRI = 48            -- Yarim gucteki ogutucu bundan agir parcayi almaz (butun insan 78 kilo)
HATA_HAKKI = 3
sigorta, takili, verilen = 0, 0, 0
ev_aldi, oturan = {}, {}
SIGORTA_PANOSU = { 28.2, 30.62, 25.43, 0 }

-- s: sandalye, kol: oldurme kolu, cihaz: makine (x, y, z, baktigi yon). kisi: KURBANLAR'daki sirasi
OYUNLAR = {
    { id = "yatak", ad = "TERAZI", kisi = { 1, 2 }, s = { { 21.15, 34.025, 26.75, 12 }, { 22.95, 34.025, 26.75, 348 } }, kol = { { 21.74, 34.025, 26.5, 0 }, { 22.36, 34.025, 26.5, 0 } }, cihaz = { 22.05, 34.025, 28.2, 0 } },
    { id = "cati", ad = "MUZIK KUTUSU", kisi = { 3 }, s = { { 29.4, 36.65, 29.7, 0 } }, kol = { { 28.6, 36.65, 29.6, 0 } }, cihaz = { 30.45, 36.65, 29.6, 0 } },
    { id = "kitaplik", ad = "YALANCI SAAT", kisi = { 4 }, s = { { 32.1, 34.025, 38.75, 180 } }, kol = { { 32.82, 34.025, 38.95, 180 } }, cihaz = { 31.36, 34.025, 38.95, 180 } },
    { id = "salon", ad = "KIMILDAMA", kisi = { 5 }, s = { { 19.3, 31.4, 25.2, 45 } }, kol = { { 20.35, 31.4, 24.7, 20 } }, cihaz = { 19.3, 31.4, 25.2, 45 } },
    { id = "mutfak", ad = "KAYNAR", kisi = { 6 }, s = { { 33.45, 31.4, 28.0, 180 } }, kol = { { 32.33, 31.4, 27.1, 90 } }, cihaz = { 32.65, 31.4, 28.2, 180 } },
    { id = "calisma", ad = "FREKANS", kisi = { 7 }, s = { { 38.9, 31.4, 33.5, 270 } }, kol = { { 39.2, 31.4, 34.25, 270 } }, cihaz = { 39.15, 31.4, 32.45, 270 } },
    { id = "bodrum", ad = "KIMIN NEFESI", kisi = { 8 }, s = { { 20.0, 29.25, 25.6, 90 } }, kol = { { 22.4, 29.25, 25.12, 0 } }, cihaz = { 20.0, 29.25, 27.2, 90 } },
}
OYUN_SOZU = {   -- Ilk yaklasinca bagli olan, sonra Ev Sahibi
    yatak = { "- Yapma! Once onu dinle... ikimiz de yasayabiliriz!", "Iki can, bir terazi. Hepsini koy, esitle." },
    cati = { "- O melodiyi duyuyor musun? Yanlis calarsan ben olurum.", "Dinle ve tekrarla. Kutu unutanlari sevmez." },
    kitaplik = { "- Saatlere bak... ama hepsine inanma.", "Uc saat asili. Biri yalan soyluyor." },
    salon = { "- Dur! Televizyon acikken kimildama!", "Ben bakarken kimildama. Cok basit." },
    mutfak = { "- Sicak... cok sicak! Ibreyi yesilde tut!", "Kazan ne soguk olsun, ne kaynasin." },
    calisma = { "- Radyo... uc istasyon var. Bulamazsan beni alir.", "Uc istasyon. Kulagini iyi ac." },
    bodrum = { "(Cuvallarin birinin altindan nefes sesi geliyor.)", "Dort cuval, bir nefes. Digerleri gecen oyundan kaldi." },
}

function onunde(x, z, n, ileri, yana)        -- Cihazin onundeki, yanindaki nokta
    local a = math.rad(n)
    return x + math.sin(a) * ileri + math.cos(a) * (yana or 0), z + math.cos(a) * ileri - math.sin(a) * (yana or 0)
end

-- bag: gogus kayisinin arkada, ayak kayisinin onde baglandigi yer (yana, ileri). otur: kalcanin yuksekligi, kol: kolcaklarin yana uzakligi, bilek: bileklerin oturaktan yuksekligi
SANDALYELER = {
    GALLINERA = { otur = 0.46, kol = 0.265, bilek = 0.218, bag = { 0.272, -0.182, 0.270, 0.311 } },
    GOTIK = { otur = 0.515, kol = 0.236, bilek = 0.285, bag = { 0.225, -0.173, 0.225, 0.250 } },
    YESIL = { otur = 0.468, kol = 0.292, bilek = 0.24, bag = { 0.245, -0.200, 0.290, 0.303 } },
    TEKER = { otur = 0.527, kol = 0.262, bilek = 0.344, bag = { 0.255, -0.185, 0.240, 0.268 } },
}
SANDALYE = { yatak1 = "YESIL", yatak2 = "YESIL", salon1 = "YESIL", kitaplik1 = "GOTIK", o = "GOTIK" }   -- Digerleri GALLINERA, bodrumdakiler TEKER
function sandalye_turu(ad) return SANDALYE[ad] or (ad:find("bodrum") and "TEKER") or "GALLINERA" end

function koltuk(ad, s, acik)
    local tur = sandalye_turu(ad)
    nesne_sil("kemer " .. ad)
    nesne_sil("kayis " .. ad)
    nesne("koltuk " .. ad, "SANDALYE_" .. tur, s[1], s[2], s[3], s[4])
    nesne("kayis " .. ad, (acik and "KAYIS_ACIK_" or "KAYIS_") .. tur, 0, 0, 0, 0, 1, "koltuk " .. ad)
end

function oturt(kisi, ad, s)
    local t = SANDALYELER[sandalye_turu(ad)]
    koltuk(ad, s)
    nesne("kemer " .. ad, "GOGUS_KAYISI_" .. sandalye_turu(ad), 0, t.otur + 0.52, 0, 0, 1, "koltuk " .. ad)
    engel(s[1], s[2] + t.otur / 2, s[3], 0.62, t.otur, 0.56, s[4], "koltuk " .. ad)
    local x, z = onunde(s[1], s[3], s[4], -0.26)            -- Sirtlik ve kolcaklar: olen icine girmesin
    engel(x, s[2] + 0.46, z, 0.5, 0.92, 0.06, s[4], "sirtlik " .. ad)
    for i = -1, 1, 2 do
        x, z = onunde(s[1], s[3], s[4], 0, i * (t.kol + 0.03))
        engel(x, s[2] + (t.otur + t.bilek - 0.06) / 2, z, 0.05, t.otur + t.bilek - 0.06, 0.42, s[4], "kolcak " .. ad .. i)
    end
    npc_otur(kisi, s[1], s[2] + t.otur - 0.005, s[3], s[4] + 180, true, t.kol, t.bilek, 0.128)
    kayisla(kisi, s, t)
end

KAYIS_BANTLARI = { "GOGUS_BANT_", "AYAK_BANT_SOL_", "AYAK_BANT_SAG_" }
function kayisla(kisi, s, t)                 -- Gogus ve ayak kayislari govdeye takilir, uclari sandalyeye gider
    kayisi_cikar(kisi)
    local tip = npc_tip(kisi)
    for i, m in ipairs(KAYIS_BANTLARI) do npc_tak(kisi, m .. tip, ({ "govde", "sol_bacak", "sag_bacak" })[i]) end
    for _, yan in ipairs({ 1, -1 }) do       -- Kisinin solu, sandalyenin +x tarafi
        local x, z = koltukta(s, yan * t.bag[1], t.bag[2])
        npc_bagla(kisi, "KAYIS_PARCA", "govde", yan * 0.135, 1.27, -0.03, x, s[2] + t.otur + 0.52, z)
        x, z = koltukta(s, yan * t.bag[3], t.bag[4])
        npc_bagla(kisi, "KAYIS_PARCA_INCE", yan > 0 and "sol_bacak" or "sag_bacak", yan * 0.10, 0.13, -0.01, x, s[2] + 0.13, z)
    end
end

function kayisi_cikar(kisi)
    npc_bagla(kisi)
    for tip = 0, 1 do for _, m in ipairs(KAYIS_BANTLARI) do npc_cikar(kisi, m .. tip) end end
end

function koltukta(s, x, z)                      -- Nesnenin kendi x ve z yonunde
    local a = math.rad(s[4])
    return s[1] + x * math.cos(a) + z * math.sin(a), s[3] - x * math.sin(a) + z * math.cos(a)
end

function kaldir(kisi, ad, s)                 -- Kayislar cozulur: yasayan kalkar, olu yere yigilir
    koltuk(ad, s, true)
    kayisi_cikar(kisi)
    if npc_yasiyor(kisi) then for _, n in ipairs({ "koltuk " .. ad, "sirtlik " .. ad, "kolcak " .. ad .. -1, "kolcak " .. ad .. 1 }) do engel_sil(n) end end
    npc_otur(kisi)
end

function yasayanlar(o)
    local l = {}
    for i, k in ipairs(o.kisi) do if npc_yasiyor(kurbanlar[k]) and not kurtuldu[kurbanlar[k]] then l[#l + 1] = i end end
    return l
end

function hata_lambasi(o, i, yanik)
    for n in ipairs(o.kol) do nesne("hata " .. o.id .. n .. i, "DUZENEK_LAMBA_" .. (yanik and 1 or 0), (i - 2) * 0.042, 1.0, 0.067, 0, 1.6, "kutu " .. o.id .. n) end
end

function sandalyede_oldur(o, i)              -- Tasma kapanir. Mutfaktaki haslanir
    local k = kurbanlar[o.kisi[i]]
    local x, y, z = npc_bas(k)
    if not npc_yasiyor(k) or not x then return end
    npc_cirpin(k, 1)
    npc_ses(k, "ciglik", 1)
    gurultu(x, y, z, 12)
    if o.id == "mutfak" then
        for n = 1, 6 do duman(x + 0.3, y - 0.4, z - 0.2, -0.4, 0.9, -0.2, 0.35, 2.2, 0.8) end
        npc_yak(k, true, 1)
        bekle(3.2)
    else
        ses_yer("tasma_sik.wav", x, y - 0.1, z, 1, 0.8)
        bekle(0.55)
        ses_yer("Grinder_Crunch_2.wav", x, y - 0.1, z, 0.8, 1.1)
        local s = o.s[i]
        local ox, oz = onunde(0, 0, s[4], 1, 0.35)
        npc_kopar(k, "bas", ox, oz)          -- One duser, arkaya degil
    end
    npc_oldur(k, 0, 0)
    ses_yer("GoreSplat.wav", x, y, z, 1, 0.9)
    kan_lekesi(x, y - 1.15, z, 0.7)
end

makine_odedi = 0
function makine_oder(k)                      -- Kolla oldurmenin karsiligi: kutunun altindan fisek dokulur
    bekle(0.7)
    local x, z = onunde(k[1], k[3], k[4], 0.34)
    ses_yer("SPAS_RackIn.wav", k[1], k[2] + 1, k[3], 0.9, 1.2)
    bekle(0.25)
    ses_yer("anahtar.wav", x, k[2] + 0.1, z, 0.8, 1.3)
    esya("SHOTGUN_SHELLS", x, k[2] + 0.01, z, 30, 0.06, FISEK_ODUL)
    makine_odedi = makine_odedi + 1
    if not yakalaniyor then yazi("Makine odedi: " .. FISEK_ODUL .. " fisek, kolun dibinde.", 3) end
end

function hata_yap(o)                         -- Ucuncude ev alir: true doner
    o.hata = o.hata + 1
    hata_lambasi(o, o.hata, true)
    local x, y, z = o.cihaz[1], o.cihaz[2] + 1, o.cihaz[3]
    ses_yer("tasma_sik.wav", x, y, z, 1, 1.15 - o.hata * 0.1)
    salla(0.06, 0.3)
    gurultu(x, y, z, 9)
    for _, i in ipairs(yasayanlar(o)) do
        local k = kurbanlar[o.kisi[i]]
        npc_ses(k, "ciglik", 0.9)
        npc_cirpin(k, 0.35 + o.hata * 0.3)
    end
    if o.hata < HATA_HAKKI then
        yazi(o.hata == 1 and "Tasma bir dis sikildi. Iki hakkim var." or "- LUTFEN! Bir daha olursa oluyorum!", 2.6)
        return false
    end
    for _, i in ipairs(yasayanlar(o)) do
        ev_aldi[kurbanlar[o.kisi[i]]] = true
        evin_aldigi = evin_aldigi + 1
        sandalyede_oldur(o, i)
    end
    paralel(function() bekle(1.2) ev_sahibi({ "Kaybettin. Bedelini o odedi." }) end)
    return true
end

-- Cihazin onunden, yanindan ve tabanindan uzakligi
SIGORTA_YERI = { yatak = { 0.13, 0, 0.534 }, cati = { 0.02, 0.29, 0.78 }, kitaplik = { 0.02, 0, 1.042 }, salon = { 0.75, 0.3, 0.01 }, mutfak = { 0.4, 0, 0.01 }, calisma = { 0.33, -0.24, 0.80 }, bodrum = { 0, 0, 0 } }
function sigorta_ver(o, adet)
    local d = o.cihaz
    local yer = SIGORTA_YERI[o.id]
    local x, z = onunde(d[1], d[3], d[4], yer[1], yer[2])
    local y = d[2] + yer[3]
    if o.id == "bodrum" then x, y, z = 21.2, BODRUM + 0.32, 27.2 nesne("sigorta kasasi", "PH_wooden_crate_01", x, BODRUM, z, 20, 0.8) end
    local ad = "sigorta " .. o.id
    nesne(ad, "OYUN_SIGORTA", x, y, z, d[4], 1.5)
    nokta(ad, adet > 1 and "Iki sigortayi al" or "Sigortayi al", x, y + 0.08, z, 1.9)
    ses_yer("anahtar.wav", x, y, z, 0.8, 0.7)
    while not kullanildi(ad) do if gidiyor then return end bekle() end
    nokta_sil(ad)
    nesne_sil(ad)
    sigorta = sigorta + adet
    ses("Wire_Connect.wav", 1)
    yazi("Sigorta: " .. sigorta .. "/" .. SIGORTA_GEREK .. (sigorta == adet and ".  Bodrumdaki panoya takilir. Yolu mutfagin altindaki mahzenden." or sigorta >= SIGORTA_GEREK and ".  Yeter. Bodrumdaki panoya takmaliyim." or "."), 4.5)
end

function oyunu_kazan(o)
    local l = yasayanlar(o)
    o.hal = "kurtuldu"
    verilen = verilen + #l
    ses("tasma_acil.wav", 0.9)
    for _, i in ipairs(l) do
        local k, s = kurbanlar[o.kisi[i]], o.s[i]
        kurtar(k)
        kaldir(k, o.id .. i, s)
        nokta_sil("kol " .. o.id .. i)
        local x, z = onunde(s[1], s[3], s[4], 0.9)
        npc_gezi(k, o.id == "bodrum" and { x, s[2], z, 22.5, BODRUM, 27.5, 27.5, BODRUM, 28.5 } or gezi_yerleri(x, s[2], z), true)
    end
    paralel(function()
        yazi(TESEKKUR[(kurtulan - 1) % #TESEKKUR + 1], 3.2)
        bekle(3.6)
        if kurtulan == #l then ev_sahibi({ "Birini biraktin. Bunu deneyen ilk sen degilsin.", "Ondan onceki simdi benim kolem." }) end
    end)
    paralel(function() sigorta_ver(o, #l) end)
end

function oyundan_cikmali() return yakalaniyor or gidiyor or can() <= 0 or not npc_yasiyor(adam) or avci_durum(adam) == "kovaliyor" end

function cihaza_gec(o, uzak, yuk, egim, yana)
    local d = o.cihaz
    local x, z = onunde(d[1], d[3], d[4], uzak, yana)
    kontrol(false)
    kamera(x, d[2] + yuk, z, d[4], egim, 0.45)
    bekle(0.45)
end

function cihazdan_cik(o)
    kamera_birak()
    kontrol(true)
    yazi("", 0.1)
end

-- MUTFAK: kazanin basinci. E isitir, birakinca sogur; yesil bolge yerinde durmaz
function oyna_mutfak(o)
    cihaza_gec(o, 0.72, 1.26, -6)
    local p, v, dolu, disari = 0.5, 0, 0, 0
    local basi, son, son_yazi = zaman(), zaman(), 0
    local tislama = ses_dongu("tv_karinca.wav", 0)
    local sonuc
    while not sonuc do
        bekle()
        local dt = math.min(zaman() - son, 0.05)
        son = zaman()
        local t = son - basi
        v = v + ((tutuluyor("E") and 1.15 or -1.0) - v * 1.9) * dt
        p = p + v * dt
        if p < 0 or p > 1 then p, v = math.max(0, math.min(1, p)), 0 end
        local yesil = 0.5 + 0.23 * math.sin(t * 0.6) + 0.07 * math.sin(t * 1.45)
        o.basinc, o.yesil = p, yesil
        nesne_koy("ibre", 0, 1.17, 0.130, 0, 0, (0.5 - p) * 240)
        nesne_koy("bant", 0, 1.17, 0.1285, 0, 0, (0.5 - yesil) * 240)
        ses_seviye(tislama, 0.05 + p * 0.35)
        if t > 1.5 then
            if math.abs(p - yesil) < 0.09 then dolu, disari = dolu + dt, math.max(0, disari - dt * 0.6)
            else dolu, disari = math.max(0, dolu - dt * 0.2), disari + dt end
        end
        if son > son_yazi then
            son_yazi = son + 0.2
            yazi(t < 4 and "E basili tut: isit     birak: sogut     Q: vazgec" or string.format("Yesilde tut:  %d / 9 saniye%s", math.floor(dolu), disari > 1.3 and "     TASMA SIKILIYOR" or ""), 1)
        end
        if disari > 3.4 then
            disari = 0
            for n = 1, 4 do duman(o.cihaz[1] + 0.2, o.cihaz[2] + 1.1, o.cihaz[3], 0.5, 0.5, -0.3, 0.3, 1.6, 0.6) end
            if hata_yap(o) then sonuc = "kaybetti" end
        elseif dolu >= 9 then sonuc = "kazandi"
        elseif basildi("Q") or oyundan_cikmali() then sonuc = "birakti" end
    end
    ses_kapat(tislama, 0.3)
    cihazdan_cik(o)
    return sonuc
end

-- CALISMA ODASI: radyoda uc istasyon. Yaklastikca karinca azalir, sinyal duyulur
function oyna_calisma(o)
    cihaza_gec(o, 0.74, 1.08, -15)
    local ist = { 89.5 + math.random() * 4, 95.8 + math.random() * 3.6, 102.2 + math.random() * 4 }
    if math.random() < 0.5 then ist[1], ist[3] = ist[3], ist[1] end
    if math.random() < 0.5 then ist[2], ist[3] = ist[3], ist[2] end
    local f, sira, tutma, son, sinir = 97.5, 1, 0, zaman(), zaman() + 28
    local karinca, sinyal = ses_dongu("tv_karinca.wav", 0.2), ses_dongu("sinyal.wav", 0)
    local sonuc
    while not sonuc do
        bekle()
        local dt = math.min(zaman() - son, 0.05)
        son = zaman()
        local yon = (tutuluyor("D") and 1 or 0) - (tutuluyor("A") and 1 or 0)
        f = math.max(88, math.min(108, f + yon * dt * 3.2))
        o.fark = ist[sira] - f
        local yakin = math.max(0, 1 - math.abs(f - ist[sira]) / 1.7)
        nesne_koy("dugme", -0.0718, 0.8717, 0.06, 0, 0, -(f - 88) * 40)
        nesne_parla("sinyal lambasi", 0.05 + 2.2 * yakin ^ 3, 0.04 + 1.5 * yakin ^ 3, 0.02)
        ses_seviye(karinca, 0.34 * (1 - yakin * 0.85))
        ses_seviye(sinyal, 0.8 * yakin ^ 2)
        tutma = math.abs(f - ist[sira]) < 0.24 and tutma + dt or 0
        yazi(string.format("%.1f MHz      A / D  istasyonu ara      %d / 3      %d saniye      Q: vazgec", f, sira - 1, math.max(0, math.ceil(sinir - son))), 1)
        if tutma > 1.0 then
            ses("kutu_nota.wav", 0.6, 1.2)
            nesne_parla("istasyon " .. sira, 0.2, 2.4, 0.4)
            sira, tutma, sinir = sira + 1, 0, son + 28
            if sira > 3 then sonuc = "kazandi" end
        elseif son > sinir then
            sinir = son + 28
            if hata_yap(o) then sonuc = "kaybetti" end
        elseif basildi("Q") or oyundan_cikmali() then sonuc = "birakti" end
    end
    if sonuc == "birakti" then for i = 1, 3 do nesne_parla("istasyon " .. i, 0.03, 0.03, 0.03) end end
    ses_kapat(karinca, 0.2)
    ses_kapat(sinyal, 0.1)
    cihazdan_cik(o)
    return sonuc
end

-- KITAPLIK: tavandan sarkan uc saat, ayni renkte uc kadran. Saatlerden biri yalan soyler
SAAT_RENK = { "KIRMIZI", "BEYAZ", "YESIL" }
SAAT_ISIGI = { { 2.0, 0.12, 0.08 }, { 1.4, 1.4, 1.3 }, { 0.1, 1.7, 0.6 } }
SAAT_YERI = { { 31.45, 35.55, 34.8, 180 }, { 32.45, 35.6, 36.0, 0 }, { 32.4, 35.5, 37.3, 180 } }
function oyna_kitaplik(o)
    cihaza_gec(o, 0.66, 1.02, -17)
    yazi(o.kural .. "     A / D: kadran sec     E: bir saat ileri     F: kilidi dene     Q: saatlere bak", 120)
    local sec, sonuc = 2, nil
    while not sonuc do
        bekle()
        if basildi("A") then sec = math.max(1, sec - 1) ses("tasma_tik.wav", 0.6, 1.3) end
        if basildi("D") then sec = math.min(3, sec + 1) ses("tasma_tik.wav", 0.6, 1.3) end
        nesne_koy("secili kadran", (sec - 2) * 0.17, 0.69, 0.126, 0, 90, 0)
        if basildi("E") then
            o.kadran[sec] = o.kadran[sec] % 12 + 1
            nesne_koy("kadran akrep " .. sec, 0, 0, 0, 0, 0, -o.kadran[sec] * 30)
            ses("tasma_tik.wav", 0.9)
        end
        if basildi("F") then
            local dogru = true
            for i = 1, 3 do dogru = dogru and o.kadran[i] == o.cevap[i] end
            if dogru then sonuc = "kazandi"
            elseif hata_yap(o) then sonuc = "kaybetti"
            else bekle(1.6) yazi(o.kural .. "     A / D: kadran sec     E: bir saat ileri     F: kilidi dene     Q: saatlere bak", 120) end
        end
        if not sonuc and (basildi("Q") or oyundan_cikmali()) then sonuc = "birakti" end
    end
    cihazdan_cik(o)
    if sonuc == "birakti" then yazi(o.kural, 3.5) end
    return sonuc
end

-- YATAK ODASI: iki kisi, bir terazi. Butun agirliklar kefede, iki yan esit olmali
AGIRLIKLAR = { { 2, 3, 4, 6, 7 }, { 1, 3, 5, 6, 9 }, { 2, 5, 6, 8, 9 }, { 1, 4, 6, 7, 10 }, { 3, 4, 5, 8, 12 } }
KEFE_YERI = { { -0.044, 0.040 }, { 0.044, 0.040 }, { 0, -0.044 }, { -0.076, -0.034 }, { 0.076, -0.034 } }
function teraziyi_ciz(o, aci)
    local a = math.rad(aci)
    nesne_koy("terazi kolu", 0, 1.22, -0.05, 0, 0, aci)
    local ucu = { { -0.28 * math.cos(a), 1.198 - 0.28 * math.sin(a) }, { 0.28 * math.cos(a), 1.198 + 0.28 * math.sin(a) } }
    for i = 1, 2 do nesne_koy("kefe " .. i, ucu[i][1], ucu[i][2], -0.05) end
    local dolu = { 0, 0 }
    for i, w in ipairs(o.agirlik) do
        local y = o.yer[i]
        if y == 0 then nesne_koy("agirlik " .. i, -0.39 + i * 0.13, 0.534, 0.13)
        else
            dolu[y] = dolu[y] + 1
            local k = KEFE_YERI[dolu[y]]
            nesne_koy("agirlik " .. i, ucu[y][1] + k[1], ucu[y][2] - 0.357, -0.05 + k[2])
        end
    end
end
function oyna_yatak(o)
    cihaza_gec(o, 0.90, 1.24, -21)
    local aci, sonuc, son, sinir = o.aci or 0, nil, zaman(), zaman() + 30
    while not sonuc do
        bekle()
        local dt = math.min(zaman() - son, 0.05)
        son = zaman()
        for i = 1, 5 do
            if basildi(tostring(i)) then
                o.yer[i] = (o.yer[i] + 1) % 3
                ses("anahtar.wav", 0.5, 1.5 - o.agirlik[i] * 0.06)
            end
        end
        local sol, sag, bos = 0, 0, 0
        for i, w in ipairs(o.agirlik) do if o.yer[i] == 1 then sol = sol + w elseif o.yer[i] == 2 then sag = sag + w else bos = bos + 1 end end
        aci = aci + (math.max(-15, math.min(15, (sol - sag) * 1.9)) - aci) * math.min(1, dt * 4)
        o.aci = aci
        teraziyi_ciz(o, aci + math.sin(son * 1.7) * 0.4)
        local liste = ""
        for i, w in ipairs(o.agirlik) do liste = liste .. string.format("[%d] %d kg %s    ", i, w, o.yer[i] == 0 and "masada" or o.yer[i] == 1 and "SOL" or "SAG") end
        yazi(liste .. string.format("F: kilitle    %d saniye", math.max(0, math.ceil(sinir - son))), 1)
        if basildi("F") then
            if bos == 0 and sol == sag then sonuc = "kazandi"
            else
                sinir = son + 32
                if hata_yap(o) then sonuc = "kaybetti" else yazi(bos > 0 and "Hepsi kefede olmali." or "Esit degil.", 1.8) bekle(1.2) end
            end
        elseif son > sinir then
            sinir = son + 32
            if hata_yap(o) then sonuc = "kaybetti" end
        elseif basildi("Q") or oyundan_cikmali() then sonuc = "birakti" end
    end
    cihazdan_cik(o)
    return sonuc
end

-- CATI: kutu bir melodi calar, her seferinde bir nota uzar
TUS_RENK = { { 2.6, 0.25, 0.15 }, { 0.2, 2.0, 0.35 }, { 0.2, 0.5, 2.8 }, { 2.4, 1.6, 0.15 } }
TUS_NOTA = { 1.0, 1.1892, 1.4983, 1.5874 }
function tusa_bas(i, sure)
    local r = TUS_RENK[i]
    nesne_parla("tus " .. i, r[1], r[2], r[3])
    ses("kutu_nota.wav", 0.9, TUS_NOTA[i])
    bekle(sure)
    nesne_parla("tus " .. i, r[1] * 0.07, r[2] * 0.07, r[3] * 0.07)
end
function oyna_cati(o)
    cihaza_gec(o, 0.66, 1.42, -36)
    local boy, sonuc = 3, nil
    while not sonuc do
        yazi("Dinle...", 6)
        bekle(0.8)
        local dizi = {}
        for i = 1, boy do
            repeat dizi[i] = math.random(4) until i < 3 or dizi[i] ~= dizi[i - 1] or dizi[i] ~= dizi[i - 2]
            tusa_bas(dizi[i], 0.42)
            bekle(0.14)
        end
        yazi("Tekrarla:  1  2  3  4        Q: vazgec", 30)
        o.dizi = dizi
        local i, bitis_ = 1, zaman() + 6
        while i <= boy and not sonuc do
            bekle()
            local basilan
            for n = 1, 4 do if basildi(tostring(n)) then basilan = n end end
            if basilan then
                tusa_bas(basilan, 0.16)
                bitis_ = zaman() + 6
                if basilan == dizi[i] then i = i + 1 else i = -1 break end
            elseif zaman() > bitis_ then i = -1 break
            elseif basildi("Q") or oyundan_cikmali() then sonuc = "birakti" end
        end
        if not sonuc then
            if i == -1 then
                if hata_yap(o) then sonuc = "kaybetti" else bekle(1.4) end
            else
                boy = boy + 1
                bekle(0.5)
                if boy > 6 then sonuc = "kazandi" end
            end
        end
    end
    cihazdan_cik(o)
    return sonuc
end

-- SALON: televizyonda Ev Sahibi varken kimildanmaz. Karincaliyken yurunur, kayis E ile cozulur
function oyna_salon(o)
    local s = o.s[1]
    local cozulen, sonuc = 0, nil
    local function icerde() return alanda(18.1, 24.1, 25.8, 31.0, ZEMIN) end
    yazi("Televizyon karincaliyken yuru. O gorununce KIMILDAMA.", 4)
    while not sonuc do
        tv_ozel[2] = "kar"
        local son, bitis_ = zaman(), zaman() + 2.0 + math.random() * 2.2
        while zaman() < bitis_ and not sonuc do
            bekle()
            local dt = math.min(zaman() - son, 0.05)
            son = zaman()
            local x, y, z = oyuncu()
            if (x - s[1]) ^ 2 + (z - s[3]) ^ 2 < 2.0 then
                if tutuluyor("E") then cozulen = cozulen + dt / 3.6 end
                yazi(string.format("E basili tut: kayisi coz   %d%%", math.min(100, math.floor(cozulen * 100))), 0.3)
            end
            if cozulen >= 1 then sonuc = "kazandi"
            elseif not icerde() or oyundan_cikmali() then sonuc = "birakti" end
        end
        if sonuc then break end
        ses_yer("tv_acil.wav", TVLER[2][2], TVLER[2][3] + 0.2, TVLER[2][4], 1, 1.4)     -- Citirti: bakmak uzere
        bekle(0.6)
        tv_ozel[2] = "ev"
        bekle(0.12)
        local bx, _, bz = oyuncu()
        bitis_ = zaman() + 1.5 + math.random() * 1.8
        while zaman() < bitis_ and not sonuc do
            bekle()
            local x, _, z = oyuncu()
            if oyundan_cikmali() then sonuc = "birakti"
            elseif (x - bx) ^ 2 + (z - bz) ^ 2 > 0.012 or (tutuluyor("E") and (x - s[1]) ^ 2 + (z - s[3]) ^ 2 < 2.0) then
                yazi("EV SAHIBI:  Gordum.", 1.6)
                if hata_yap(o) then sonuc = "kaybetti" end
                bekle(0.9)
                break
            end
        end
    end
    tv_ozel[2] = nil
    return sonuc
end

-- BODRUM: dort cuval, birinin altinda nefes var
function bodrumu_kur(o)
    local yerler = { 25.6, 26.67, 27.73, 28.8 }
    o.canli = math.random(4)
    o.cuval = {}
    for i, z in ipairs(yerler) do
        local s = { 20.0, BODRUM, z, 90 }
        local k
        if i == o.canli then
            k = kurbanlar[o.kisi[1]]
            o.s[1] = s
            oturt(k, "bodrum1", s)
        else                          -- Olu ama dik baglanmis: cuvali cekilince yigilir
            k = npc(0, s[1], s[2], s[3], 270)
            oturt(k, "bodrum olu " .. i, s)
        end
        npc_tak(k, "OYUN_CUVAL", "bas")
        o.cuval[i] = k
    end
    o.nefes = ses_dongu("nefes.wav", 0)
    ses_koy(o.nefes, 20.15, BODRUM + 1.2, yerler[o.canli], 0.32, 3.4)
end
function oyna_bodrum(o)     -- Hangisini acarsa
    local acilan
    while not acilan do
        for i, k in ipairs(o.cuval) do
            if not o.acik[i] then nokta("cuval " .. i, "Cuvalini cek", 20.2, BODRUM + 1.22, 25.6 + (i - 1) * 1.067, 1.5) end
            if kullanildi("cuval " .. i) then acilan = i end
        end
        if #yasayanlar(o) == 0 or gidiyor then return "birakti" end
        bekle()
    end
    for i = 1, 4 do nokta_sil("cuval " .. i) end
    o.acik[acilan] = true
    ses("bogulma.wav", 0.25, 1.6)
    npc_cikar(o.cuval[acilan], "OYUN_CUVAL")
    if acilan == o.canli then return "kazandi" end
    npc_oldur(o.cuval[acilan], 0, 0)
    nesne_sil("kemer bodrum olu " .. acilan)
    ses("gordu2.wav", 0.6, 0.9)
    isik("Bodrum lamba 2", 0.1)
    bekle(0.12) isik("Bodrum lamba 2", 1.2) bekle(0.1) isik("Bodrum lamba 2", 0.2) bekle(0.2) isik("Bodrum lamba 2", 1)
    if hata_yap(o) then return "kaybetti" end
    bekle(1)
    yazi("Bu coktan olmus. Nefesi dinlemeliyim.", 3)
    return "birakti"
end

function makineleri_kur()
    for _, o in ipairs(OYUNLAR) do
        o.hata, o.hal, o.acik = 0, "bekliyor", {}
        for n, k in ipairs(o.kol) do
            nesne("kutu " .. o.id .. n, "OYUN_KOL_KUTUSU", k[1], k[2], k[3], k[4])
            nesne("kol " .. o.id .. n, "OYUN_KOL", 0.15, 0.9812, -0.0113, 0, 1, "kutu " .. o.id .. n)
            engel(k[1], k[2] + 0.55, k[3], 0.24, 1.1, 0.2, k[4], "kutu " .. o.id .. n)
        end
        for i = 1, HATA_HAKKI do hata_lambasi(o, i, false) end
        if o.id == "bodrum" then bodrumu_kur(o) else for i, k in ipairs(o.kisi) do oturt(kurbanlar[k], o.id .. i, o.s[i]) end end
    end
    for _, o in ipairs(OYUNLAR) do
        if o.id ~= "bodrum" then
            local s, c = o.s[1], o.cihaz
            local x, z = onunde((s[1] + c[1]) / 2, (s[3] + c[3]) / 2, c[4], 0.75)
            if o.id == "yatak" then x, z = 22.05, 27.5 end
            isik_ekle("Oyun lambasi " .. o.id, x, s[2] + 2.15, z, 1, 0.78, 0.52, 2.9, 1.1)
            if o.id == "mutfak" or o.id == "calisma" or o.id == "kitaplik" then      -- Oyuncunun golgesi makineye dusmesin
                local mx, mz = onunde(c[1], c[3], c[4], 0.42, o.id == "kitaplik" and 0.3 or -0.3)
                isik_ekle("Makine isigi " .. o.id, mx, c[2] + 1.62, mz, 1, 0.80, 0.56, 1.5, 0.75)
            end
        end
    end
    local function cihaz(o, model, boy) local d = o.cihaz nesne("cihaz " .. o.id, model, d[1], d[2], d[3], d[4]) engel(d[1], d[2] + boy[2] / 2, d[3], boy[1], boy[2], boy[3], d[4], "cihaz " .. o.id) end
    local function ek(ad, model, o, x, y, z, boy, egim) nesne(ad, model, x, y, z, 0, boy or 1, "cihaz " .. o) if egim then nesne_koy(ad, x, y, z, 0, egim, 0) end end
    local yatak, cati, kitaplik, _, mutfak, calisma = table.unpack(OYUNLAR)

    cihaz(mutfak, "OYUN_KAZAN", { 0.46, 1.3, 0.44 })
    ek("bant", "OYUN_BANT", "mutfak", 0, 1.17, 0.1285)
    ek("ibre", "OYUN_IBRE", "mutfak", 0, 1.17, 0.130)

    cihaz(calisma, "OYUN_RADYO", { 0.72, 0.8, 0.5 })
    ek("dugme", "OYUN_RADYO_DUGME", "calisma", -0.0718, 0.8717, 0.06)
    ek("sinyal lambasi", "OYUN_TUS", "calisma", 0.0438, 0.9697, 0.236, 0.2, 90)
    nesne_parla("sinyal lambasi", 0.04, 0.03, 0.01)
    for i = 1, 3 do ek("istasyon " .. i, "OYUN_TUS", "calisma", 0.1555, 0.985 - i * 0.0385, 0.236, 0.17, 90) nesne_parla("istasyon " .. i, 0.03, 0.03, 0.03) end

    cihaz(kitaplik, "OYUN_SAAT_KILIDI", { 0.6, 1.04, 0.24 })
    ek("secili kadran", "OYUN_TUS", "kitaplik", 0, 0.69, 0.126, 0.3, 90)
    nesne_parla("secili kadran", 2.2, 1.5, 0.5)
    kitaplik.kadran, kitaplik.cevap = { 12, 12, 12 }, {}
    local yalanci, kayma = math.random(3), math.random(2) * (math.random() < 0.5 and 1 or -1)
    for i, renk in ipairs(SAAT_RENK) do
        local ad, y, gosterir = "kadran " .. i, SAAT_YERI[i], math.random(12)
        kitaplik.cevap[i] = (gosterir - (i == yalanci and kayma or 0) - 1) % 12 + 1
        nesne(ad, "OYUN_KADRAN", (i - 2) * 0.17, 0.80, 0.134, 0, 1, "cihaz kitaplik")   -- Dolaba asili cep saatleri, ustlerinde saatin rengi
        nesne("kadran akrep " .. i, "OYUN_KADRAN_AKREP", 0, 0, 0, 0, 1, ad)
        nesne("kadran yelkovan " .. i, "OYUN_KADRAN_YELKOVAN", 0, 0, 0, 0, 1, ad)
        ek("kadran rengi " .. i, "OYUN_TUS", "kitaplik", (i - 2) * 0.17, 0.945, 0.126, 0.3, 90)
        nesne_parla("kadran rengi " .. i, table.unpack(SAAT_ISIGI[i]))
        nesne("saat " .. i, "OYUN_SAAT_" .. renk, y[1], y[2], y[3], y[4])
        nesne("saat ipi " .. i, "KUMAR_IP", y[1], y[2] + 1.2, y[3], 0)
        nesne("akrep " .. i, "OYUN_AKREP_" .. renk, 0, 0, 0, 0, 1, "saat " .. i)
        nesne_koy("akrep " .. i, 0, 0, 0, 0, 0, -gosterir * 30)
        nesne("yelkovan " .. i, "OYUN_YELKOVAN_" .. renk, 0, 0, 0, 0, 1, "saat " .. i)
    end
    kitaplik.kural = SAAT_RENK[yalanci] .. " saat " .. math.abs(kayma) .. " saat " .. (kayma > 0 and "ILERI" or "GERI") .. " gidiyor."
    isik_ekle("Saat isigi", 32.0, 36.2, 35.4, 1, 0.82, 0.6, 2.6, 0.9)

    cihaz(yatak, "OYUN_TERAZI", { 0.84, 0.53, 0.42 })
    ek("terazi kolu", "OYUN_TERAZI_KOL", "yatak", 0, 1.22, -0.05)
    for i = 1, 2 do ek("kefe " .. i, "OYUN_TERAZI_KEFE", "yatak", i == 1 and -0.28 or 0.28, 1.198, -0.05) end
    yatak.agirlik, yatak.yer = {}, { 0, 0, 0, 0, 0 }
    for _, w in ipairs(AGIRLIKLAR[math.random(#AGIRLIKLAR)]) do table.insert(yatak.agirlik, math.random(#yatak.agirlik + 1), w) end
    for i, w in ipairs(yatak.agirlik) do ek("agirlik " .. i, "OYUN_AGIRLIK_" .. w, "yatak", -0.39 + i * 0.13, 0.534, 0.13, 0.88) end
    teraziyi_ciz(yatak, 0)

    cihaz(cati, "OYUN_KUTU", { 0.72, 0.8, 0.48 })
    for i, r in ipairs(TUS_RENK) do ek("tus " .. i, "OYUN_AMPUL", "cati", -0.375 + i * 0.15, 0.78, 0.15) nesne_parla("tus " .. i, r[1] * 0.07, r[2] * 0.07, r[3] * 0.07) end

    odalari_hazirla()
    local p = SIGORTA_PANOSU
    nesne("sigorta panosu", "OYUN_SIGORTA_KUTUSU", p[1], p[2], p[3], p[4])
    for i, t in ipairs({ { "A", 26.2, 26.2, 60 }, { "A", 30.1, 26.1, 300 } }) do
        nesne("bodrum masa " .. i, "PH_small_wooden_table_01", t[2], BODRUM, t[3], t[4])
        nesne("bodrum tv " .. i, "PH_Television_01", t[2], BODRUM + 0.53, t[3], t[4])
        TVLER[#TVLER + 1] = { t[1], t[2], BODRUM + 0.53, t[3], t[4], 1 }
    end
    paralel(function() for _, o in ipairs(OYUNLAR) do paralel(function() oyunu_yurut(o) end) paralel(function() kollari_izle(o) end) end end)
    paralel(panoyu_izle)
end

OYNA = { yatak = oyna_yatak, cati = oyna_cati, kitaplik = oyna_kitaplik, salon = oyna_salon, mutfak = oyna_mutfak, calisma = oyna_calisma, bodrum = oyna_bodrum }

-- Makine basindaki bes oyun R++ ile: rpp/odalar.rpp. O kullanilamazsa yukaridaki Lua halleri oynanir
MAKINE = { mutfak = { 0.72, 1.26, -6 }, calisma = { 0.74, 1.08, -15 }, kitaplik = { 0.66, 1.02, -17 }, yatak = { 0.90, 1.24, -21 }, cati = { 0.66, 1.42, -36 } }

function odalari_hazirla()                   -- Bulmacalarin baslangici
    if not rpp_var("odalar") then return end
    local o = {}
    for _, x in ipairs(OYUNLAR) do o[x.id] = x end
    rpp_yaz("odalar", "kural", o.kitaplik.kural)
    for i = 1, 3 do
        rpp_yaz("odalar", "kadran" .. i, o.kitaplik.kadran[i])
        rpp_yaz("odalar", "cevap" .. i, o.kitaplik.cevap[i])
    end
    rpp_yaz("odalar", "aci", 0)
    for i, w in ipairs(o.yatak.agirlik) do
        rpp_yaz("odalar", "agirlik" .. i, w)
        rpp_yaz("odalar", "yer" .. i, 0)
    end
end

function makinede_oyna(o)
    local m = MAKINE[o.id]
    if not m or not rpp_var("odalar") then return OYNA[o.id](o) end
    cihaza_gec(o, m[1], m[2], m[3])
    rpp_basla("odalar", o.id)
    local son, sonuc, bozuk = zaman(), nil, false
    while not sonuc and not bozuk do
        bekle()
        local hal = rpp_kare("odalar", zaman() - son)
        son = zaman()
        if hal == "hata" then
            if o.id == "mutfak" then for n = 1, 4 do duman(o.cihaz[1] + 0.2, o.cihaz[2] + 1.1, o.cihaz[3], 0.5, 0.5, -0.3, 0.3, 1.6, 0.6) end end
            if hata_yap(o) then sonuc = "kaybetti" end
            son = zaman()
        elseif not hal then bozuk = true
        elseif hal ~= "suruyor" then sonuc = hal
        elseif oyundan_cikmali() then sonuc = "birakti" end
    end
    rpp_bitir("odalar")
    cihazdan_cik(o)
    if bozuk then
        for i = 1, 3 do nesne_koy("kadran akrep " .. i, 0, 0, 0, 0, 0, -OYUNLAR[3].kadran[i] * 30) end
        return OYNA[o.id](o)
    end
    if sonuc == "birakti" and o.id == "kitaplik" then yazi(o.kural, 3.5) end
    return sonuc
end

function oyunu_yurut(o)
    local d, ad = o.cihaz, "oyun " .. o.id
    local x, z = onunde(d[1], d[3], d[4], 0.15)
    local kat = d[2]
    local tanitti = false
    while not gidiyor do
        if #yasayanlar(o) == 0 then break end
        local px, py, pz = oyuncu()
        local yakin = math.abs(py - kat) < 1.2 and (px - d[1]) ^ 2 + (pz - d[3]) ^ 2 < (o.id == "salon" and 70 or 9) and not yakalaniyor
        if yakin and o.id == "salon" and not alanda(18.1, 24.1, 25.8, 30.9, ZEMIN) then yakin = false end
        if yakin and not tanitti then
            tanitti = true
            npc_ses(kurbanlar[o.kisi[1]], "inilti", o.id == "bodrum" and 0.2 or 0.8)
            local function tanit()
                yazi(OYUN_SOZU[o.id][1], 3)
                bekle(3.1)
                if not o.oynuyor and #yasayanlar(o) > 0 then yazi("EV SAHIBI:  " .. OYUN_SOZU[o.id][2], 3.4) end
            end
            if o.id == "salon" then tanit() bekle(2.8) else paralel(tanit) end
        end
        local sonuc
        if o.id == "salon" or o.id == "bodrum" then
            if yakin and tanitti and avci_durum(adam) ~= "kovaliyor" then sonuc = OYNA[o.id](o) end
        elseif kullanildi(ad) then
            nokta_sil(ad)
            o.oynuyor = true
            sonuc = makinede_oyna(o)
            o.oynuyor = false
        else nokta(ad, "Oyna: " .. o.ad, x, kat + 1.12, z, 1.8) end
        if sonuc == "kazandi" then nokta_sil(ad) if o.nefes then ses_kapat(o.nefes, 0.5) end oyunu_kazan(o) return end
        if sonuc == "kaybetti" then break end
        bekle(0.1)
    end
    nokta_sil(ad)
    if o.nefes then ses_kapat(o.nefes, 0.1) end
    if o.hal == "bekliyor" then o.hal = "oldu" end
end

function kollari_izle(o)
    while not gidiyor do
        local kalan = 0
        for n, k in ipairs(o.kol) do
            local kisi, ad = kurbanlar[o.kisi[n]], "kol " .. o.id .. n
            if npc_yasiyor(kisi) and not kurtuldu[kisi] then
                kalan = kalan + 1
                if kullanildi(ad) then
                    nokta_sil(ad)
                    ses_yer("agir_kilit.wav", k[1], k[2] + 1, k[3], 0.8, 1.2)
                    local basi = zaman()
                    while zaman() - basi < 0.22 do nesne_koy(ad, 0.15, 0.9812, -0.0113, 0, 118 * math.min(1, (zaman() - basi) / 0.2), 0) bekle() end
                    sandalyede_oldur(o, n)
                    paralel(function() makine_oder(k) end)
                else nokta(ad, "Kolu cek: oldur, " .. FISEK_ODUL .. " fisek al", k[1], k[2] + 1.02, k[3], 1.6) end
            else nokta_sil(ad) end
        end
        if kalan == 0 then return end
        bekle(0.1)
    end
end

function panoyu_izle()       -- Bodrumdaki dort bos yuva
    local p = SIGORTA_PANOSU
    while takili < SIGORTA_GEREK and not gidiyor do
        if kullanildi("ana pano") then
            nokta_sil("ana pano")
            if sigorta <= takili then
                yazi("Dort bos yuva, catidaki ogutucunun hatti. Her oyunun makinesinde bir sigorta var.", 5)
                bekle(2)
            end
            while takili < math.min(sigorta, SIGORTA_GEREK) do
                takili = takili + 1
                nesne("takili " .. takili, "OYUN_SIGORTA", -0.168 + (takili - 1) * 0.112, -0.109, 0.127, 0, 1, "sigorta panosu")
                ses("Wire_Connect.wav", 1)
                ses("trafo.wav", 0.2, 0.8 + takili * 0.1)
                bekle(0.55)
            end
            if takili < SIGORTA_GEREK then yazi(takili > 0 and "Takili: " .. takili .. "/" .. SIGORTA_GEREK or "", 2.5) end
        else nokta("ana pano", "Ogutucunun sigortalari  " .. takili .. "/" .. SIGORTA_GEREK, p[1], p[2], p[3] + 0.1, 1.9) end
        bekle(0.1)
    end
    nokta_sil("ana pano")
end

-- Sandalyesinde olenin kayislari acilir, yere yigilir: kesilip catidaki tartiya tasinacak et
function olenleri_izle()
    local bakildi, ilk = {}, true
    while npc_yasiyor(adam) and not gidiyor do
        for _, o in ipairs(OYUNLAR) do
            for n, i in ipairs(o.kisi) do
                local k = kurbanlar[i]
                if not bakildi[k] and not npc_yasiyor(k) then
                    bakildi[k] = true
                    if not kurtuldu[k] then
                        npc_cikar(k, "TASMA")
                        npc_cikar(k, "TASMA_KIRMIZI")
                        bekle(1.1)
                        local s = o.s[n]
                        ses_yer("tasma_acil.wav", s[1], s[2] + 0.6, s[3], 0.8, 0.8)
                        kaldir(k, o.id .. n, s)
                        if not ev_aldi[k] then
                            if not yakalaniyor and ilk then
                                bekle(3.2)
                                yazi("Ana kapi 150 kilo et istiyor. Bicakla kesip catidaki tartiya tasimaliyim.", 5)
                            end
                            ilk = false
                        end
                    end
                end
            end
        end
        bekle(0.15)
    end
end

local function uyan()
    boguluyor = false
    oyuncu_koy(35.9, 34.025, 28.55, 270, 12)
    durus(-1.35, 74, 0, 0)
end

local function bicagi_koy() esya("KNIFE", 37.45, 35.225, 34.2, 30) end

local function pompaliyi_koy()
    esya("REMINGTON_870", 39.3, 35.025, 38.5, 0, 0.06, FISEK_SILAHTA)
    esya("SHOTGUN_SHELLS", 38.35, 35.025, 39.35, 20, 0.06, FISEK_DEPO)
end

local SISE_YERLERI = {             -- x, y, z, yon
    { 36.40, 30.4, 30.62, 20 },    -- Mahzen, fiseklerin yani
    { 21.40, 32.4, 27.93, 60 },    -- Calisma anahtarinin yani
    { 39.4, 38.15, 33.8, 100 },    -- Cati
    { 35.8, 32.6, 27.05, 40 },     -- Mutfak masasi
    { 26.86, 32.1, 39.6, 10 },     -- Merdiven altindaki sandik
    { 32.17, 35.15, 36.25, 75 },   -- Kitaplik masasi
    { 32.2, 35.6, 28.86, 130 },    -- Ust kat banyo dolabi
}
local siseler = {}
local function siseleri_koy(en_cok)   -- Bos olan yerlere
    for i, s in ipairs(SISE_YERLERI) do
        if en_cok > 0 and not (siseler[i] and esya_duruyor(siseler[i])) then
            siseler[i] = esya("MOLOTOV", s[1], s[2], s[3], s[4], SISE_BOY)
            en_cok = en_cok - 1
        end
    end
end
local function sise_sayisi() local a, b = mermi("Molotov") return a + b end

-- Televizyonun oyunu: 21. Masada iki pompali var, biri oyuncuya bakar, biri karsisindakine. Kaybedilen her el carki bir dis
-- ilerletir, ucuncu diste tetik cekilir.
KUMAR = { 37.6, 34.025, 28.55, 0.76 }        -- Yer, zemin, cuhanin yuksekligi
DIS = 3                                     -- Tetige kadar kac dis var
O_DURUR = 16                                -- Karsidaki bu sayidan sonra kart cekmez
DUZENEK = {                                 -- x, z, yon, carkin ve lambalarin tarafi
    ben = { KUMAR[1] + 0.08, KUMAR[3] + 0.47, 240, 1 },
    o = { KUMAR[1] - 0.10, KUMAR[3] - 0.47, 58, -1 },
}
carkin_acisi = { ben = 0, o = 0 }
masa_hal = ""                               -- "sira": kart mi dursun mu, "karar": oyun bitti, kazanan secer

SILAH_Y = 0.155                             -- Silahin yatagi, duzenegin tabanindan
KOL_YERI = { KUMAR[1] - 0.335, KUMAR[2] + KUMAR[4], KUMAR[3] + 0.285 }   -- Oyuncunun saginda
KOL_O = { KUMAR[1] + 0.335, KUMAR[2] + KUMAR[4], KUMAR[3] - 0.285 }      -- Karsidakinin saginda

function kolu_koy(s, kim)                      -- 0 dik, 1 sonuna kadar cekik
    local k = kim == "o" and KOL_O or KOL_YERI
    nesne_koy(kim == "o" and "kumar kolu o" or "kumar kolu", k[1], k[2] + 0.055, k[3], kim == "o" and 90 or 270, -28 + 86 * s)
end

function tetigi_koy(kim, dis, ek)           -- Her dis tetik demirini biraz geri ceker
    nesne_koy("tetik " .. kim, 0, 0.2, -0.011 * dis - (ek or 0))
end

function suzul(sure, is)                  -- is(0..1)
    local basi = zaman()
    while true do
        local t = math.min(1, (zaman() - basi) / sure)
        is(t * t * (3 - 2 * t))
        if t >= 1 then return end
        bekle()
    end
end

function masayi_kur()
    nesne("kumar kol kutusu", "KUMAR_KOL", KOL_YERI[1], KOL_YERI[2], KOL_YERI[3])
    nesne("kumar kolu", "OYUN_KOL", KOL_YERI[1], KOL_YERI[2] + 0.055, KOL_YERI[3], 270, 0.95)
    nesne("kumar kol kutusu o", "KUMAR_KOL", KOL_O[1], KOL_O[2], KOL_O[3], 180)
    nesne("kumar kolu o", "OYUN_KOL", KOL_O[1], KOL_O[2] + 0.055, KOL_O[3], 90, 0.95)
    kolu_koy(0)
    kolu_koy(0, "o")
    nesne("masa", "KUMAR_MASA", KUMAR[1], KUMAR[2], KUMAR[3])
    engel(KUMAR[1], KUMAR[2] + KUMAR[4] / 2, KUMAR[3], 1.06, KUMAR[4], 1.54, 0, "masa")
    for kim, d in pairs(DUZENEK) do
        nesne("duzenek " .. kim, "DUZENEK", d[1], KUMAR[2] + KUMAR[4], d[2], d[3])
        nesne("cark " .. kim, "DUZENEK_CARK", 0.056 * d[4], 0.18, 0, 0, 1, "duzenek " .. kim)
        nesne("silah " .. kim, "DUZENEK_SILAH", 0, SILAH_Y, 0.02, 0, 1, "duzenek " .. kim)
        nesne("tetik " .. kim, "DUZENEK_TETIK", 0, 0.2, 0, 0, 1, "duzenek " .. kim)
        for i = 1, 3 do lamba(kim, i, false) end
    end
end

function lamba(kim, i, yanik)
    local s = DUZENEK[kim][4]
    nesne("lamba " .. kim .. i, "DUZENEK_LAMBA_" .. (yanik and 1 or 0), -0.062, 0.02 + i * 0.033, 0.045 + s * 0.007, s > 0 and 0 or 180, 1.15, "duzenek " .. kim)
end

function namlu(kim)                         -- Agzi ve baktigi yer
    local d = DUZENEK[kim]
    local a = math.rad(d[3])
    local x, z = math.sin(a), math.cos(a)
    return d[1] + x * 0.57, KUMAR[2] + KUMAR[4] + 0.34, d[2] + z * 0.57, d[1] + x * 1.2, KUMAR[2] + KUMAR[4] + 0.44, d[2] + z * 1.2
end

function carki_dondur(kim, kac)             -- Bir dis ilerler
    local d = DUZENEK[kim]
    local basi, once = zaman(), carkin_acisi[kim]
    ses_yer("tasma_sik.wav", d[1], KUMAR[2] + 1, d[2], 1, 0.9)
    while true do
        local t = math.min(1, (zaman() - basi) / 0.9)
        local s = math.floor(t * 4) / 4 + math.max(0, (t * 4) % 1 - 0.55) / 0.45 / 4        -- Takilarak doner
        carkin_acisi[kim] = once + 120 * math.min(1, s)
        nesne_koy("cark " .. kim, 0.056 * d[4], 0.18, 0, 0, carkin_acisi[kim])
        tetigi_koy(kim, kac - 1 + s)
        if t >= 1 then break end
        bekle()
    end
    lamba(kim, kac, true)
    ses_yer("SPAS_RackIn.wav", d[1], KUMAR[2] + 1, d[2], 1, 0.85)
end

function atesle(kim)
    tetigi_koy(kim, 3, 0.014)
    silah_at(namlu(kim))
    paralel(function()                      -- Geri teper, yataginda sallanip durur
        local basi = zaman()
        while zaman() - basi < 0.9 do
            local t = zaman() - basi
            local s = math.exp(-t * 6)
            nesne_koy("silah " .. kim, 0, SILAH_Y + 0.02 * s, 0.02 - 0.09 * s * math.cos(t * 16), 0, -9 * s * math.cos(t * 11))
            bekle()
        end
        nesne_koy("silah " .. kim, 0, SILAH_Y, 0.02, 0, 0)
    end)
end

function duzenegi_sifirla()
    for kim in pairs(DUZENEK) do
        for i = 1, 3 do lamba(kim, i, false) end
        suzul(0.5, function(s) tetigi_koy(kim, 3 * (1 - s)) end)
    end
end

-- Carka sokulan el: disli sikisir, zorlar, yerinden firlar. Yatagi bosalan silah yana devrilir
function duzenek_dagil(kim)
    local d = DUZENEK[kim]
    local s1 = d[4]
    ses_yer("tasma_sik.wav", d[1], KUMAR[2] + 1, d[2], 0.8, 1.5)
    paralel(function()
        local acik = carkin_acisi[kim]
        suzul(0.32, function(s) nesne_koy("cark " .. kim, (0.056 + 0.10 * s) * s1, 0.18 + 0.09 * math.sin(s * math.pi) - 0.165 * s * s, 0.10 * s, 0, acik + 300 * s) end)
        ses_yer("Flashbang_Bounce.wav", d[1], KUMAR[2] + 0.8, d[2], 0.8, 0.8)
        suzul(0.9, function(s) nesne_koy("cark " .. kim, (0.156 + 0.05 * s) * s1, 0.015, 0.10 + 0.09 * s, 260 * s, 0, 90) end)
    end)
    suzul(0.25, function(s) tetigi_koy(kim, 3 * (1 - s), -0.02 * s) end)
    ses_yer("SPAS_RackOut.wav", d[1], KUMAR[2] + 1, d[2], 1, 0.7)
    suzul(0.45, function(s)               -- Namlu bosluga doner ve masaya duser
        s = s * s
        nesne_koy("silah " .. kim, 0.03 * s * s1, SILAH_Y - 0.03 * s, 0.02, -48 * s * s1, 14 * s, 40 * s * s1)
    end)
    ses_yer("kapi_yumruk.wav", d[1], KUMAR[2] + 0.8, d[2], 0.5, 1.5)
    for i = 1, 3 do lamba(kim, i, false) end
end

function kart_degeri(el)
    local toplam, as = 0, 0
    for _, k in ipairs(el) do
        local d = k.r == "A" and 11 or tonumber(k.r) or 10
        toplam = toplam + d
        if k.r == "A" then as = as + 1 end
    end
    while toplam > 21 and as > 0 do toplam, as = toplam - 10, as - 1 end
    return toplam
end

-- Bir elin toplami, elin onunde cuhanin ustunde. "7+?" gibi de olur
yazili = { ben = 0, o = 0 }
function toplami_yaz(kim, metin, orta)
    for i = 1, yazili[kim] do nesne_sil("rakam " .. kim .. i) end
    yazili[kim] = #metin
    local x = KUMAR[1] + (kim == "ben" and -0.238 or 0.032)
    local boy = kim == "ben" and 1.1 or 1.55                   -- Uzaktaki daha buyuk ki okunsun
    for i = 1, #metin do
        local c = metin:sub(i, i)
        nesne("rakam " .. kim .. i, "RAKAM_" .. (c == "?" and 10 or c == "+" and 11 or c), x, KUMAR[2] + KUMAR[4] + 0.003, (orta or KUMAR[3]) + (i - (#metin + 1) / 2) * 0.034 * boy, 270, boy)
    end
end

function kart_oyunu(kesin)                  -- kesin: bir kere kaybeden bu sefer hep kazanir
    local mx, my, mz = KUMAR[1], KUMAR[2] + KUMAR[4], KUMAR[3]
    local deste, kartlar, no = {}, {}, 0
    local px, py, pz = mx + 0.02, my + 0.012, mz - 0.29     -- Destenin yeri

    local function karistir()
        deste = {}
        for _, s in ipairs({ "S", "H", "D", "C" }) do
            for _, r in ipairs({ "A", "2", "3", "4", "5", "6", "7", "8", "9", "10", "J", "Q", "K" }) do deste[#deste + 1] = { r = r, s = s } end
        end
        for i = #deste, 2, -1 do local j = math.random(i) deste[i], deste[j] = deste[j], deste[i] end
        ses("kart_karistir.wav", 0.7)
    end

    local function cevir(k, acik, sure)      -- Oldugu yerde ters duz olur
        local once, basi = k.acik and 0 or 180, zaman()
        k.acik = acik
        ses("kart_cevir.wav", 0.7)
        while true do
            local t = math.min(1, (zaman() - basi) / sure)
            nesne_koy(k.ad, k.x, k.y + math.sin(t * math.pi) * 0.06, k.z, 270 + k.egri, 0, once + ((acik and 0 or 180) - once) * t)
            if t >= 1 then break end
            bekle()
        end
    end

    local function sec(uygun)                -- Destenin ustune uygun bir kart gelir
        local l = {}
        for i, k in ipairs(deste) do if uygun(k) then l[#l + 1] = i end end
        if #l > 0 then deste[#deste + 1] = table.remove(deste, l[math.random(#l)]) end
    end

    local function hazirla(el, benim, onceki)
        local function olursa(k)
            local yeni = { k }
            for _, e in ipairs(el) do yeni[#yeni + 1] = e end
            return kart_degeri(yeni)
        end
        if benim then sec(function(k) return olursa(k) <= 21 and (#el > 0 or k.r ~= "A") end)
        elseif #el == 0 then sec(function(k) return kart_degeri({ k }) >= 5 and kart_degeri({ k }) <= 9 end)
        elseif #el == 1 then sec(function(k) local n = olursa(k) return n >= 12 and n <= 15 and k.r ~= "A" end)
        else
            local hedef = math.random() < 0.5 and onceki >= 18
            sec(function(k) local n = olursa(k) if hedef then return n >= 16 and n < onceki end return n > 21 end)
        end
    end

    local function ver(el, benim, acik, onceki)      -- Desteden bir kart kayar
        if kesin then hazirla(el, benim, onceki or 0) end
        local k = table.remove(deste)
        no = no + 1
        k.ad, k.acik, k.egri = "kart " .. no, false, (math.random() - 0.5) * 7
        el[#el + 1] = k
        local ara = math.min(0.105, 0.30 / math.max(1, #el - 1))      -- Cogalinca ust uste biner, silaha degmez
        local kayan = {}
        for i, e in ipairs(el) do
            kayan[i] = { e, e.z or 0 }
            e.x, e.y, e.z = mx + (benim and -0.13 or 0.14), my + 0.002 + i * 0.0009, mz - 0.16 + (i - 1) * ara
        end
        nesne(k.ad, "KART_" .. k.r .. "_" .. k.s, px, py, pz, 270)
        kartlar[#kartlar + 1] = k.ad
        ses("kart_" .. math.random(3) .. ".wav", 0.8)
        local basi = zaman()
        while true do
            local t = math.min(1, (zaman() - basi) / 0.32)
            local s = t * t * (3 - 2 * t)
            for i = 1, #kayan - 1 do
                local e, once = kayan[i][1], kayan[i][2]
                nesne_koy(e.ad, e.x, e.y, once + (e.z - once) * s, 270 + e.egri, 0, e.acik and 0 or 180)
            end
            nesne_koy(k.ad, px + (k.x - px) * s, py + (k.y - py) * s + math.sin(t * math.pi) * 0.03, pz + (k.z - pz) * s, 270 + k.egri * s, 0, 180)
            if t >= 1 then break end
            bekle()
        end
        if acik then cevir(k, true, 0.22) end
    end

    local function topla()
        for _, ad in ipairs(kartlar) do nesne_sil(ad) end
        kartlar = {}
    end

    local function sik(benim, kalan)         -- Kaybedenin carki
        carki_dondur(benim and "ben" or "o", DIS == 1 and 3 or 3 - kalan)
        if benim then
            salla(0.03, 0.5)
            if kalan == 1 then kalp_baslat(1.0) karart(0.12, 1) end
        elseif npc_yasiyor(bagli) then npc_ses(bagli, kalan <= 1 and "ciglik" or "inilti", 1) end
        bekle(0.7)
    end

    for i = 1, 7 do nesne("deste " .. i, "KART_K_S", px, my + i * 0.0016, pz, 270) nesne_koy("deste " .. i, px, my + i * 0.0016, pz, 268 + i, 0, 180) end
    local ben, o, hile = DIS, DIS, true
    local function durumu_yaz() gorev("Tetige kalan   -   sana: " .. ben .. " dis,  ona: " .. o .. " dis") end
    karistir()
    bekle(1)
    while ben > 0 and o > 0 do
        if #deste < 16 then karistir() bekle(1.2) end
        topla()
        toplami_yaz("ben", "") toplami_yaz("o", "")
        local benim, onun = {}, {}
        local function durum(ek)
            durumu_yaz()
            local acik = {}
            for _, k in ipairs(onun) do if k.acik then acik[#acik + 1] = k end end
            toplami_yaz("ben", tostring(kart_degeri(benim)), (benim[1].z + benim[#benim].z) / 2)
            toplami_yaz("o", kart_degeri(acik) .. (#acik < #onun and "+?" or ""), (onun[1].z + onun[#onun].z) / 2)
            yazi(ek or "", ek and 60 or 0.1)
        end
        ver(benim, true, true) ver(onun, false, false) ver(benim, true, true) ver(onun, false, true)
        while kart_degeri(benim) < 21 do
            durum("E  kart cek     F  dur" .. (hile and "     R  hile" or ""))
            local tus
            masa_hal = "sira"
            while not tus do
                tus = basildi("E") and "E" or basildi("F") and "F" or hile and basildi("R") and "R" or nil
                bekle()
            end
            masa_hal = ""
            if tus == "F" then break end
            if tus == "E" then ver(benim, true, true)
            else
                hile = false
                yazi("Televizyon karinca oldu. Simdi!", 1.6)
                tv_hal = "kar"
                bekle(0.6)
                local k = onun[1]
                cevir(k, true, 0.35) durum() bekle(1.6) cevir(k, false, 0.3)
                tv_hal = "ev"
            end
        end
        local b = kart_degeri(benim)
        durum()
        bekle(0.6)
        cevir(onun[1], true, 0.35)
        durum()
        bekle(0.7)
        if b <= 21 then
            while kart_degeri(onun) < O_DURUR or (kart_degeri(onun) < b and kart_degeri(onun) < 17) do ver(onun, false, true, b) durum() bekle(0.7) end
        end
        local n = kart_degeri(onun)
        local sonuc = b > 21 and "o" or n > 21 and "ben" or b > n and "ben" or n > b and "o" or "yok"
        yazi((b > 21 and "Sen " .. b .. ": gectin." or n > 21 and "O " .. n .. ": gecti." or "Sen " .. b .. "   -   o " .. n .. ".") .. (sonuc == "ben" and "  El senin." or sonuc == "o" and "  El onun." or "  Berabere."), 3)
        bekle(1.3)
        if sonuc == "o" then ben = ben - 1 durumu_yaz() sik(true, ben)
        elseif sonuc == "ben" then o = o - 1 durumu_yaz() sik(false, o) end
        bekle(0.8)
    end
    topla()
    toplami_yaz("ben", "") toplami_yaz("o", "")
    gorev()
    return ben > 0
end

-- Tavandan iple iner, olenin onunde asili kalir
function anahtar_indir(x, y, z)
    local tavan, basi, sure = KUMAR[2] + 2.5, zaman(), 3.2
    nesne("anahtar ipi", "KUMAR_IP", x, tavan, z)
    nesne("kanca", "KUMAR_KANCA", x, tavan, z)
    nesne("inen anahtar", "SmallKey", x, tavan, z, 0, 1.8)
    ses_yer("ip_gerilme.wav", x, tavan - 0.4, z, 0.8, 1.2)
    paralel(function() for i = 1, 7 do ses_yer("tasma_tik.wav", x, tavan - 0.2, z, 0.8, 0.8) bekle(sure / 7) end end)
    while true do
        local t = zaman() - basi
        local s = math.min(1, t / sure)
        s = s * s * (3 - 2 * s)
        local alt = tavan + (y - tavan) * s
        local boy = tavan - alt
        local sallan = 3.2 * math.exp(-math.max(0, t - sure) * 1.2) * math.min(1, t)
        local a, b = math.rad(sallan * math.sin(t * 3.1)), math.rad(sallan * 0.7 * math.sin(t * 2.3 + 1))
        local ux, uz = x + math.sin(a) * boy, z + math.sin(b) * boy
        for i = 0, 2 do                    -- Ip bir metre, uzadikca parca eklenir
            if boy > i then
                if i > 0 and not ip_parca[i] then nesne("anahtar ipi" .. i, "KUMAR_IP", x, tavan, z) ip_parca[i] = true end
                local ust = math.max(0, boy - (i + 1))
                nesne_koy("anahtar ipi" .. (i > 0 and i or ""), x + (ux - x) * ust / boy, tavan - ust, z + (uz - z) * ust / boy, 0, -math.deg(b), math.deg(a))
            end
        end
        nesne_koy("kanca", ux, alt, uz, 0)
        nesne_koy("inen anahtar", ux, alt - 0.03, uz, t * 25, 0, 90)
        if t > sure + 1.6 then break end
        bekle()
    end
    nesne_sil("inen anahtar")
    anahtar("pasli", "Pasli anahtar", x, y - 0.03, z, 20, false, "", 1.8)
end
ip_parca = {}

MASA_O, MASA_BEN = { 38.62, 34.025, 28.55, 270 }, { 36.62, 34.025, 28.55, 90 }
benim = nil
function masadan_kalk()             -- Kayislar acilir
    kamera_birak()
    npc_sil(benim)
    koltuk("ben", MASA_BEN, true)
    oyuncu_koy(36.72, UST, KUMAR[3] - 0.78, 285, -14)
    kontrol(true)
    if kurtuldu[bagli] then
        kaldir(bagli, "o", MASA_O)
        npc_koy(bagli, 38.7, UST, KUMAR[3] + 0.85, 100)
        npc_gezi(bagli, { 38.7, UST, KUMAR[3] + 0.85, 35.4, UST, 30.4 }, true)
    end
end

function acilis_oyunu()
    local mx, my, mz = KUMAR[1], KUMAR[2] + KUMAR[4], KUMAR[3]
    bicagi_koy()                                     -- Hep eski odasinda
    ev_sahibi({ "Uyandin. Guzel.", "Citayi yukseltmek istiyordun. Bu evi sen secmedin. Ev seni secti.",
        "Oyun yirmi bir. Kaybettigin her el, carki bir dis ilerletir.",
        "Uc dis, bir tetik. Namlularin biri sana bakiyor, biri ona.",
        "Kazanan kapidan cikar." }, true, true)
    local kaybetti = false
    while not kart_oyunu(kaybetti) do
        kaybetti = true
        ses_yer("Drag.wav", KOL_O[1], KOL_O[2], KOL_O[3], 0.7, 1.4)
        suzul(0.6, function(s) kolu_koy(s, "o") tetigi_koy("ben", 3, 0.006 * s) end)
        atesle("ben")
        paralel(function() bekle(3) kolu_koy(0, "o") end)
        karart(1, 0.04)
        kalp_durdur(0.1)
        bekle(1.6)
        bitis("KAYBETTIN", "Ev Sahibi eglendi.", "Bir el daha veriyor. Sans bu sefer sende.", "R  -  yeniden otur")
        while not basildi("R") do bekle() end
        bitis()
        duzenegi_sifirla()
        carkin_acisi.ben, carkin_acisi.o = 0, 0
        karart(0, 1)
        bekle(0.6)
    end
    kalp_durdur(3)

    -- Tetik cekilmeden once: karar kazananin
    masa_hal = "kazandin"
    ev_sahibi({ "Kazandin. Tetige bir tik kaldi, o da senin.", "Kolu cek, bitsin. Ya da elini carka sok, dursun. Bedelini sen odersin." }, true, true)
    yazi("E  kolu cek: o olur          F  elini carka sok: ikiniz de yasarsiniz", 120)
    local secim
    masa_hal = "karar"
    while not secim do
        secim = basildi("E") and "sik" or basildi("F") and "el" or nil
        bekle()
    end
    masa_hal = "secildi"
    yazi("", 0.1)
    karart(0, 0.5)
    if secim == "sik" then
        npc_ses(bagli, "ciglik", 1)
        suzul(0.6, function(s) kamera_bagla("koltuk", 0.06 * s, 1.68 - 0.05 * s, 0.05 * s, -20 * s, 55 - 45 * s, 30 - 22 * s, -28) end)
        ses_yer("Drag.wav", KOL_YERI[1], KOL_YERI[2], KOL_YERI[3], 0.7, 1.4)
        suzul(0.7, function(s) kolu_koy(0.55 * s) tetigi_koy("o", 3, 0.006 * s) end)
        bekle(0.25)
        ses_yer("tasma_sik.wav", KOL_YERI[1], KOL_YERI[2], KOL_YERI[3], 1, 0.8)
        suzul(0.16, function(s) kolu_koy(0.55 + 0.45 * s) end)
        atesle("o")
        salla(0.14, 0.7)
        tasma_cikar(bagli)
        npc_kopar(bagli, "bas")
        npc_oldur(bagli, 2.6, 1.3)
        ses("GoreSplat.wav", 1, 0.9)
        kan_lekesi(mx + 0.9, UST, mz + 0.2, 0.9)
        bekle(1.4)
        anahtar_indir(mx + 0.26, my + 0.12, mz)          -- Olenin onune
    else
        local d = DUZENEK.o
        local basi = zaman()
        while zaman() - basi < 0.9 do          -- Carka uzanir
            local s = (zaman() - basi) / 0.9
            s = s * s * (3 - 2 * s)
            kamera_bagla("koltuk", 0.10 * s, 1.68 - 0.06 * s, -0.10 * s, 34 * s, 55 - 45 * s, 30 - 22 * s, -28)
            bekle()
        end
        yazi("Elimi disliye soktum.", 2)
        for i = 1, 3 do
            ses_yer("tasma_sik.wav", d[1], KUMAR[2] + 1, d[2], 1, 0.8 - i * 0.05)
            ses("GoreSplat.wav", 0.9, 1 + i * 0.1)
            ses(i == 3 and "Grinder_Crunch_2.wav" or "darbe.wav", 0.7, 1.2)
            carkin_acisi.o = carkin_acisi.o + 6
            nesne_koy("cark o", 0.056 * d[4], 0.18, 0, 0, carkin_acisi.o)
            salla(0.12, 0.6)
            karart(0.85, 0.05)
            bekle(0.25)
            karart(0.15, 0.4)
            kan_lekesi(d[1] - 0.45, UST, d[2] + 0.1 * i, 0.4)
            bekle(0.5)
        end
        yazi("Disli sikisti!", 1.6)
        for i = 1, 5 do                         -- Mekanizma zorlar, demir titrer
            suzul(0.09, function(s) nesne_koy("cark o", 0.056 * d[4], 0.18, 0, 0, carkin_acisi.o + 13 * s) tetigi_koy("o", 3, 0.007 * s) end)
            ses_yer("tasma_tik.wav", d[1], KUMAR[2] + 1, d[2], 1, 0.6)
            suzul(0.09, function(s) nesne_koy("cark o", 0.056 * d[4], 0.18, 0, 0, carkin_acisi.o + 13 * (1 - s)) tetigi_koy("o", 3, 0.007 * (1 - s)) end)
        end
        karart(0, 0.3)
        duzenek_dagil("o")
        yazi("Disli kirildi, silah yatagindan dustu. Kimse olmeyecek.", 3)
        bekle(1.6)
        titreme(1)
        kurtar(bagli)
        karart(0, 1.5)
        bekle(0.8)
        anahtar_indir(mx + 0.02, my + 0.12, mz)
    end
    for i = 1, 3 do lamba("ben", i, false) end
    ses("tasma_acil.wav", 0.8, 0.9)
    masadan_kalk()
    if secim == "sik" then
        yazi("Anahtar onun onunde asili.", 3.5)
        gorev("Anahtari al, odadan cik")
        paralel(function() bekle(3.8) ev_sahibi({ "Dusunmedin bile. Seni sevdim.", "Evdekilerin her biri bir oyunun icinde. Yanlarindaki kolu cek, olsunler. Kapi yuz elli kilo et ister: kes, catidaki makineye at.", "Ama her olu kolemi buyutur." }) end)
    else
        yazi("Elim... Bir daha duzgun nisan alamam.", 3)
        gorev("Anahtari al, odadan cik")
        paralel(function()
            bekle(3.4)
            yazi("- Neden... neden yaptin bunu?", 2.5)
            bekle(2.9)
            yazi("- Pompali depoda. Herkes kendi odasinda bir oyunun icinde. Kazanirsan kurtulurlar.", 5)
            bekle(5.4)
            ev_sahibi({ "Ilginc. Elini benim icin harcadin.", "Kolu cek, makinem sana fisek versin. Etini de kapiya odersin.", "Ya da kazan, sigortasini al.", "Dort sigorta ogutucuyu uyandirir. Kolem ancak orada olur." })
        end)
    end
end

local function uyanis()
    silahlari_al()
    isik("Koridor", 0.95)
    isik("Ust koridor", 0.9)
    uyan()

    for i, k in ipairs(KURBANLAR) do
        kurbanlar[i] = npc(k[1], k[2], k[3], k[4], k[5])
        tasma_tak(kurbanlar[i])
    end
    bagli = kurbanlar[#KURBANLAR]
    oturt(bagli, "o", MASA_O)
    npc_cirpin(bagli, 0.15)
    benim = npc(0, MASA_BEN[1], MASA_BEN[2], MASA_BEN[3], 270)   -- Kendi govdemiz: basimizi egince gorunur
    oturt(benim, "ben", MASA_BEN)
    makineleri_kur()
    for _, ad in ipairs({ "Rockingchair 4", "vintage crutches 2", "small wooden table 4", "Television 2", "concrete cat statue 1", "painted wooden stool 4" }) do harita_sil(ad) end
    masayi_kur()
    nesne("tv masasi", "PH_small_wooden_table_01", TVLER[1][2], UST, TVLER[1][4], TVLER[1][5])
    nesne("televizyon", "PH_Television_01", TVLER[1][2], TVLER[1][3], TVLER[1][4], TVLER[1][5])
    nesne("koltuk", "KART_K_S", 36.86, UST - 0.4, KUMAR[3], 270)
    isik_ekle("Masa isigi", KUMAR[1] - 0.05, KUMAR[2] + 1.75, KUMAR[3], 1, 0.80, 0.55, 3.0, 1.6)
    paralel(televizyonlar)
    paralel(cigliklari_izle)

    -- Merdiven yolu hep acik, adam katlar arasinda dolasir
    kapi_ac("Ust merdiven kapisi")
    kapi_ac("Merdiven kapisi")
    kapi_ac("Arka koridor kapisi")
    kapi_ac("Hasta kapisi")

    anahtar("yatak", "Yatak odasi anahtari", 31.92, 35.625, 28.85, 70, false, "", ANAHTAR_BOY)
    anahtar("kitaplik", "Kitaplik anahtari", 39.4, 38.15, 34.15, 65, true, "", ANAHTAR_BOY)
    anahtar("calisma", "Calisma odasi anahtari", 21.62, 32.4, 27.9, 5, true, "", ANAHTAR_BOY)
    pompaliyi_koy()
    esya("SHOTGUN_SHELLS", 36.55, 30.4, 30.7, 35, 0.06, FISEK_MAHZEN)
    siseleri_koy(#SISE_YERLERI)
    saklanma_yerleri()

    adam = katil(20, 31.4, 32, 270)

    kontrol(false)
    durus(0, 0, 0, 0)                      -- Masada oturuyor, yerde yatmiyor
    kamera_bagla("koltuk", 0, 1.68, 0, 0, 0, 0, -78)
    karart(1)
    bekle(1.6)
    kalp_baslat(0.9)
    karart(0.55, 2)
    bekle(2.0)
    karart(0.95, 0.8)
    bekle(1.0)
    yazi("Basim...", 2)
    karart(0.15, 1.6)
    local basi = zaman()
    while zaman() - basi < 1.8 do          -- Basini masadan kaldirir
        local s = (zaman() - basi) / 1.8
        s = s * s * (3 - 2 * s)
        kamera_bagla("koltuk", 0, 1.50 + 0.18 * s, 0.1 * (1 - s), 0, 0, 0, -78 + 50 * s)
        bekle()
    end
    kamera_bagla("koltuk", 0, 1.68, 0, 0, 55, 30, -28)     -- Bundan sonra fareyle bakar
    karart(0, 1)
    baslangic = zaman()
    kalp_durdur(6)
    acilis_oyunu()
end

-- Cati merdiveninin kafesi. Kilidi cocuk odasindaki panoda: kare, daire, ucgen ------

local KAFES = { 29.865, 34.025, 36.62 }       -- Kanadin mentesesi
local SEKIL_PANO = { 22.0, 32.75, 37.2 }      -- Cocuk odasinin duvari
local SEKILLER = {   -- Panodaki yeri, parcanin durdugu yer, bos yuvanin soyledigi
    { ad = "KARE",  isim = "Kare parca",  yan = -0.18, 27.96, 35.15, 26.86, 20,  "Kare yuva bos. Altina kazinmis: MISAFIR ODASI" },
    { ad = "DAIRE", isim = "Daire parca", yan = 0,     36.5,  30.1,  32.32, 0,   "Daire yuva bos. Altina kazinmis: MAHZEN" },
    { ad = "UCGEN", isim = "Ucgen parca", yan = 0.18,  18.58, 35.36, 34.2, 20, "Ucgen yuva bos. Altina kazinmis: HASTA ODASI" },
}
local sekil_takili, cati_acik = 0, false

local function kafes_lambasi(yesil)
    nesne("kafes lambasi", yesil and "GATE_LAMP_GREEN" or "GATE_LAMP_RED", 28.768, 35.27, 36.702, 0)
    if yesil then nesne_parla("kafes lambasi", 0.2, 2.2, 0.45) else nesne_parla("kafes lambasi", 2.6, 0.12, 0.06) end
end

local function sekil_lambasi(s, yesil)
    local ad = "sekil lambasi " .. s.ad
    nesne(ad, yesil and "GATE_LAMP_GREEN" or "GATE_LAMP_RED", SEKIL_PANO[1] + 0.023, SEKIL_PANO[2] + 0.105, SEKIL_PANO[3] - s.yan, 90)
    if yesil then nesne_parla(ad, 0.2, 2.2, 0.45) else nesne_parla(ad, 2.6, 0.12, 0.06) end
end

local function cati_kafesi(acik)
    isik_ekle("Sekil isigi", SEKIL_PANO[1] + 0.5, SEKIL_PANO[2] + 0.75, SEKIL_PANO[3], 1, 0.78, 0.5, 1.9, 0.9)
    nesne("sekil panosu", "SEKIL_PANO", SEKIL_PANO[1], SEKIL_PANO[2], SEKIL_PANO[3], 90)
    nesne("cati kapisi", "GATE_LEAF", KAFES[1], KAFES[2], KAFES[3], acik and 268 or 180)
    kafes_lambasi(acik)
    for _, s in ipairs(SEKILLER) do
        sekil_lambasi(s, acik)
        if acik then nesne("parca " .. s.ad, "SEKIL_" .. s.ad, SEKIL_PANO[1] + 0.0225, SEKIL_PANO[2] - 0.03, SEKIL_PANO[3] - s.yan, 90) end
    end
    if not acik then engel(29.36, 35.05, 36.62, 1.02, 2.1, 0.06, 0, "cati kapisi") end
    cati_acik = acik
end

local function sekli_tak(s)
    local ad, x, y, z = "parca " .. s.ad, SEKIL_PANO[1], SEKIL_PANO[2] - 0.03, SEKIL_PANO[3] - s.yan
    nesne(ad, "SEKIL_" .. s.ad, x + 0.2, y, z, 90)
    local basladi, SURE = zaman(), 0.55
    while true do
        local t = math.min(1, (zaman() - basladi) / SURE)
        nesne_koy(ad, x + 0.0225 + 0.18 * (1 - t) ^ 2, y, z, 90, 0, 25 * (1 - t) ^ 2)
        if t >= 1 then break end
        bekle()
    end
    ses("agir_kilit.wav", 0.6, 1.7)
    sekil_lambasi(s, true)
end

local function kafesi_ac()
    ses("trafo.wav", 0.35)
    ses_yer("kapi_otomatik.wav", 28.8, 35.1, 36.6, 1.0)
    kafes_lambasi(true)
    bekle(0.75)
    engel_sil("cati kapisi")
    ses_yer("parmaklik_acil.wav", KAFES[1], KAFES[2] + 1, KAFES[3], 1.0)
    cati_acik = true
    local basladi, SURE = zaman(), 2.1
    while true do
        local t = math.min(1, (zaman() - basladi) / SURE)
        nesne_koy("cati kapisi", KAFES[1], KAFES[2], KAFES[3], 180 + 88 * (1 - (1 - t) ^ 2.2) + math.sin(t * 26) * 0.5 * (1 - t))
        if t >= 1 then break end
        bekle()
    end
end

local adami_sal
local function cati_kilidi()
    cati_kafesi(false)
    for _, s in ipairs(SEKILLER) do
        anahtar(s.ad, s.isim, s[1], s[2], s[3], s[4], false, "SEKIL_" .. s.ad .. "_YERDE", PARCA_BOY)
        nokta("yuva " .. s.ad, "Yuvaya bak", SEKIL_PANO[1] + 0.04, SEKIL_PANO[2] - 0.03, SEKIL_PANO[3] - s.yan, 1.8)
    end
    paralel(function()
        while not cati_acik and (yakalaniyor or not alanda(28, 36.2, 29.9, 38.8, UST)) do bekle(0.2) end
        if not cati_acik then yazi("Cati kafesle kapali. Kilidinde uc sekil var: kare, daire, ucgen.", 5) end
    end)
    paralel(function()
        while sekil_takili == 0 and (yakalaniyor or not alanda(22, 35.6, 24.6, 38.8, ZEMIN)) do bekle(0.2) end
        if sekil_takili == 0 then yazi("Duvarda uc bos yuva: kare, daire, ucgen. Kablosu yukari, catiya gidiyor.", 5) end
    end)
    while sekil_takili < 3 do
        for _, s in ipairs(SEKILLER) do
            if not s.takili then
                if alindi(s.ad) and not s.elde then
                    s.elde = true
                    nokta_sil("yuva " .. s.ad)
                    nokta("yuva " .. s.ad, s.isim .. "yi tak", SEKIL_PANO[1] + 0.04, SEKIL_PANO[2] - 0.03, SEKIL_PANO[3] - s.yan, 1.8)
                    yazi(s.isim .. ". Bir yuvaya oturacak gibi.", 3.5)
                elseif kullanildi("yuva " .. s.ad) then
                    nokta_sil("yuva " .. s.ad)
                    if s.elde then
                        s.takili = true
                        sekli_tak(s)
                        sekil_takili = sekil_takili + 1
                    else
                        yazi(s[5], 4)
                        nokta("yuva " .. s.ad, "Yuvaya bak", SEKIL_PANO[1] + 0.04, SEKIL_PANO[2] - 0.03, SEKIL_PANO[3] - s.yan, 1.8)
                    end
                end
            end
        end
        bekle()
    end
    kafesi_ac()
    yazi("Yukarida demir bir kapi acildi. Cati!", 4)
    for _, k in ipairs(CATI_DEVRIYE) do DEVRIYE[#DEVRIYE + 1] = k end
    while npc_yasiyor(adam) and (yakalaniyor or avci_durum(adam) ~= "devriye") do bekle(0.3) end
    if npc_yasiyor(adam) then adami_sal() end
end

-- Catidaki kilitli oda: ceset ogutucu ve tarti. Tarti ana kapinin kilidini tutar ---

local HEDEF_KG = 150
local tarti_tamam, oda_goruldu = false, false
local MAKINE = { 19.16, 36.65, 32.4 }

local makine_calisiyor = false
local function makineyi_ayarla(calissin)
    makine_calisiyor = calissin
    ogutucu_calistir("ogutucu", calissin)
    nokta_sil("makine")
    nokta("makine", calissin and "Ogutucuyu durdur" or "Ogutucuyu calistir", MAKINE[1] + 0.13, MAKINE[2] + 1.13, MAKINE[3] - 0.29, 1.6)
end

local function ogutucu_odasi()
    local mx, my, mz = MAKINE[1], MAKINE[2], MAKINE[3]
    ogutucu("ogutucu", mx, my, mz, 90, HEDEF_KG)
    nesne("kanli yazi", "KANLI_YAZI", 18.112, 38.35, 33.66, 90, 0.72)
    for i, k in ipairs({ { 1, 19.5, 38.75, 29.8, 30 }, { 2, 21, 39.01, 33.6, 100 }, { 1, 21, 39.05, 30.5, 200 }, { 2, 22.5, 39.15, 30.9, 65 }, { 1, 22.5, 38.8, 34.1, 300 }, { 1, 19.5, 38.7, 34.3, 10 } }) do
        nesne("kanca " .. i, "ET_KANCASI_" .. k[1], k[2], k[3], k[4], k[5])
    end
    for _, k in ipairs({ { 20.6, 36.65, 32.3, 1.5 }, { 21.5, 36.65, 31.6, 1.1 }, { 19.7, 36.65, 30.8, .8 }, { 22.6, 36.65, 32.1, .9 }, { 21.1, 36.65, 33.7, 1.2 }, { 21, 36.65, 30.4, 1.0 } }) do kan_lekesi(k[1], k[2] + 0.02, k[3], k[4]) end

    makineyi_ayarla(false)
    ogutucu_sinir("ogutucu", PARCA_SINIRI)
    paralel(function()                -- Buyuk gelen sikisir, geri atilir
        local son = -100
        while true do
            if son_oyun then ogutucu_sinir("ogutucu", 0) return end
            local kg = ogutucu_takildi("ogutucu")
            if kg and zaman() - son > 6 and not yakalaniyor then
                son = zaman()
                yazi(string.format("Sikisti: %d kilo birden almiyor. Bicakla parcalamaliyim.", math.floor(kg + 0.5)), 4)
            end
            bekle(0.1)
        end
    end)
    paralel(function()
        while true do
            if kullanildi("makine") then makineyi_ayarla(not makine_calisiyor) end
            bekle()
        end
    end)
    paralel(function()
        while yakalaniyor or not alanda(18.1, 27.4, 23.8, 36.6, CATI) do bekle(0.2) end
        oda_goruldu = true
        ses("korku.wav", 0.6, 0.9)
        yazi("Ceset ogutucu... Yaninda da bir tarti.", 4)
        bekle(4.5)
        yazi("Tartinin kablosu ana kapiya gidiyor. 150 kilo et istiyor.", 4.5)
        bekle(5)
        yazi(son_oyun and "Artik tam gucte. Onu buraya atabilirim." or "Yarim gucte: butun ceset almaz. Kesip parca parca atmaliyim.", 5)
    end)
end

local function tartiyi_bekle()
    while ogutucu_durum("ogutucu") < HEDEF_KG do bekle(0.1) end
    while yakalaniyor do bekle(0.2) end
    if not npc_yasiyor(adam) then return end   -- O ogutuldu: polis yolda
    tarti_tamam = true
    ses("agir_kilit.wav", 1.0)
    salla(0.12, 0.4)
    kilit_ac("Dis kapisi")
    kapi_ac("Dis kapisi")
    bekle(1.2)
    if not npc_yasiyor(adam) then return end
    yazi(npc_yasiyor(adam) and "Asagida agir bir kilit acildi. Ana kapi! Yakalanmadan arabaya kosmaliyim." or "Asagida agir bir kilit acildi. Ana kapi!", 5)
end

-- Katil evde dolasir. Gorurse kovalar, duyarsa bakmaya gelir. ----------

local maske_takili = false
function baygin_suresi() return son_oyun and BAYGIN_SON or BAYGIN[kandirdi and #BAYGIN or math.min(fark + 1, #BAYGIN)] end
function adami_sal()   -- Oldugu yerden, su anki haliyle
    local a = ASAMALAR[asama]
    avci(adam, a.gez, math.min(a.kos + fark * 0.15, 5.6), DEVRIYE)
    avci_duyu(adam, a.gorus, a.duyma, a.sabir)
    avci_delikler(adam, DELIKLER)
    avci_bayilma(adam, baygin_suresi())
    ip_ver(adam, not a.balta)
    avci_alet(adam, a.balta and "PH_wooden_axe" or "", a.balta)
    avci_firlat(adam, a.firlat or 0, a.aci or 0)
    avci_vahset(adam, a.vahset, a.kor)
    if a.keci and not maske_takili then
        maske_takili = true
        nesne_sil("keci basi")
        npc_tak(adam, "KATIL_KECI", "bas")
        npc_tak(adam, "KATIL_GOZ", "bas", 0, 0, 0, 0, 0, 1, 1.0, 0.12, 0.02)
    end
end

local function gucunu_topla()
    if pompali_bulundu then avci_dayanma(adam, ASAMALAR[asama].guc * (kandirdi and TUZAK_GUCU or 1) + (onun_avi + fark) * AV_GUCU, ASAMALAR[asama].sert) end
end

local function salin()   -- Yeniden dolasmaya baslar, en uzak koseden
    npc_koy(adam, 20, 31.4, 32, 270)
    adami_sal()
end

-- Yakalaninca: et odasinda uyanir, bacaklari yok, adam onu makineye atar.
-- Ikinci seferden sonra F ile gecilir.
local OTURMA = { 22.95, 33.2, 80 }   -- Govdenin kalcasi (x, z) ve baktigi yon
local sahne_izlendi = false

local function et_odasi()
    local gec = false
    local function adim()
        if sahne_izlendi and basildi("F") then gec = true end
        bekle()
        return not gec
    end
    local function dur(sure)
        local son = zaman() + sure
        while not gec and zaman() < son do adim() end
    end
    local function yumusak(t)
        t = math.max(0, math.min(1, t))
        return t * t * (3 - 2 * t)
    end

    -- Govde ve basi. Bas govdeye gore doner, fareyle de biraz bakilir
    local g = { x = OTURMA[1], y = CATI + 0.03, z = OTURMA[2], yon = OTURMA[3], egim = 0 }
    local bas_yon, bas_egim, serbest = 0, -12, 24
    local function yerlestir()
        nesne_koy("govde", g.x, g.y, g.z, g.yon, g.egim)
        kamera_bagla("govde", 0, 0.712, 0.374, bas_yon, serbest, serbest * 0.5, bas_egim)
    end
    local function goz()
        local a, e = math.rad(g.yon), math.rad(g.egim)
        local yukari, geri = 0.712 * math.cos(e) - 0.374 * math.sin(e), 0.712 * math.sin(e) + 0.374 * math.cos(e)
        return g.x + geri * math.sin(a), g.y + yukari, g.z + geri * math.cos(a)
    end
    local function bakis(x, y, z)   -- Bir yere bakmak icin basin acilari
        local ex, ey, ez = goz()
        local dx, dy, dz = x - ex, y - ey, z - ez
        local yon = math.deg(math.atan(-dx, -dz)) - g.yon
        return (yon + 180) % 360 - 180, math.deg(math.atan(dy, math.sqrt(dx * dx + dz * dz))) - g.egim
    end
    local function don(yon, egim, sure, sirada)
        local y0, e0, basi = bas_yon, bas_egim, zaman()
        while not gec do
            local t = (zaman() - basi) / sure
            bas_yon, bas_egim = y0 + (yon - y0) * yumusak(t), e0 + (egim - e0) * yumusak(t)
            if sirada then sirada() end
            yerlestir()
            if t >= 1 then break end
            adim()
        end
    end

    -- Sahne karanlikta kurulur
    local mx, my, mz = MAKINE[1], MAKINE[2], MAKINE[3]
    local calisiyordu = makine_calisiyor
    avla(adam, 0)
    local function adam_makinede() npc_koy(adam, mx + 1.0, CATI, mz + 1.05, 12) end
    adam_makinede()
    durus(0, 0, 0, 0)
    oyuncu_koy(g.x + 0.15, CATI, g.z, g.yon, 0)
    nesne("govde", "KESIK_GOVDE", g.x, g.y, g.z, g.yon)
    nesne("bacak 1", "KESIK_BACAK_SAG", mx + 0.34, my + 0.60, mz + 0.06, 270)
    nesne("bacak 2", "KESIK_BACAK_SOL", mx + 1.75, my + 0.09, mz + 0.42, 238)
    nesne_koy("bacak 2", mx + 1.75, my + 0.09, mz + 0.42, 238, 8, 14)
    if not sahne_izlendi then
        kan_lekesi(g.x - 0.35, my + 0.02, g.z - 0.05, 1.3)
        kan_lekesi(mx + 1.8, my + 0.02, mz + 0.4, 0.8)
    end
    isik_koy("Yuz isigi", g.x - 0.55, my + 1.35, g.z + 0.25)
    isik("Yuz isigi", 0.55)
    makineyi_ayarla(true)
    yerlestir()
    if sahne_izlendi then gorev("F  -  gec") end
    local kalp_sesi = ses_dongu("kalp.wav", KALP * 0.85)
    ses_hiz(kalp_sesi, 1.35)

    -- 1. Makine bir bacagi cekiyor
    local cekiyor, son_isirik, basi = true, 0, zaman() + 2.6
    paralel(function()
        while cekiyor and not gec do
            local t = math.max(0, zaman() - basi) / 8
            nesne_koy("bacak 1", mx + 0.46 - 0.95 * t, my + 0.60 - 0.04 * t, mz + 0.06 + math.sin(zaman() * 31) * 0.006, 270 + math.sin(zaman() * 23) * 1.6, -13 + 10 * t, math.sin(zaman() * 27) * 5)
            if zaman() - son_isirik > 0.42 then
                son_isirik = zaman()
                ogutucu_sicrat("ogutucu", 0.7)
            end
            bekle()
        end
        nesne_sil("bacak 1")
    end)
    local by, be = bakis(mx + 0.6, my + 0.55, mz)
    bas_yon, bas_egim = by + 14, be + 16
    yerlestir()
    dur(1.0)
    karart(0.35, 1.0)
    don(by + 6, be + 6, 1.1, adam_makinede)
    karart(0.9, 0.2)
    dur(0.3)
    karart(0, 0.9)
    yazi("Basim... Neredeyim?", 2.2)
    don(by, be, 1.4, adam_makinede)
    don(by, be, 1.4, adam_makinede)
    yazi("O makinedeki... bir bacak mi?", 2.4)
    don(by, be, 2.3, adam_makinede)

    -- 2. Kendine bakar
    don(2, -47, 1.3, adam_makinede)
    if not gec then
        ses("vurgu.wav", 1.0, 0.8)
        salla(0.25, 0.6)
    end
    don(2, -47, 0.8, adam_makinede)
    if not gec then ses("Human_0_Scream_1.wav", 1.0) end
    yazi("BACAKLARIM! BACAKLARIM YOK!", 3)
    don(-9, -50, 0.9, adam_makinede)
    don(10, -48, 0.9, adam_makinede)
    don(1, -44, 0.6, adam_makinede)

    -- 3. Adam duyar, doner, gelir
    cekiyor = false
    if not gec then ses("hirilti.wav", 0.9) avla(adam, 1.15) end
    local function adama_bak(sure, sonuna)
        local son = zaman() + sure
        while not gec and zaman() < son do
            local x, y, z = npc_konum(adam)
            local yon, egim = bakis(x, y + 1.6, z)
            bas_yon, bas_egim = bas_yon + (yon - bas_yon) * 0.09, bas_egim + (math.min(egim, 48) - bas_egim) * 0.09
            yerlestir()
            local ex, _, ez = goz()
            if math.sqrt((x - ex) ^ 2 + (z - ez) ^ 2) < 1.25 and sonuna then break end
            adim()
        end
    end
    yazi("Hayir... Yaklasma!", 2.6)
    adama_bak(6, true)
    avla(adam, 0)
    adama_bak(1.1)
    if not gec then
        ses("darbe.wav", 1.0)
        salla(0.6, 0.5)
    end
    karart(1, 0.06)
    dur(0.9)

    -- 4. Tepsiye firlatir
    local function adam_basinda() npc_koy(adam, mx + 0.95, CATI, mz + 0.98, 0) end
    g.x, g.y, g.z, g.yon, g.egim = mx + 1.75, my + 1.05, mz, 90, -22
    bas_yon, bas_egim, serbest = 0, -14, 30
    adam_basinda()
    yerlestir()
    isik_koy("Yuz isigi", mx + 0.62, my + 1.75, mz - 0.35)
    isik("Yuz isigi", 0.42)
    karart(0, 0.12)
    if not gec then ses("Human_0_Scream_0.wav", 1.0) end
    basi = zaman()
    while not gec do
        local t = math.min(1, (zaman() - basi) / 0.5)
        g.x, g.y, g.egim = mx + 1.75 - 0.72 * t, my + 1.05 - 0.83 * t * t, -22 + 38 * t
        adam_basinda()
        yerlestir()
        if t >= 1 then break end
        adim()
    end
    if not gec then ses("darbe.wav", 1.0, 0.8) end
    salla(0.5, 0.4)
    yazi("HAYIR! HAYIR!", 2)
    don(0, -30, 0.5, adam_basinda)
    local yy, ye = bakis(mx + 0.95, CATI + 1.6, mz + 0.98)
    don(math.min(yy, 80), math.min(ye, 45), 0.45, adam_basinda)
    don(math.min(yy, 80), math.min(ye, 45), 0.9, adam_basinda)
    don(0, -30, 0.35, adam_basinda)

    -- 5. Merdaneler
    basi, son_isirik = zaman(), 0
    local bas_x, ciglik, karardi = g.x, 0, false
    while not gec do
        local t = (zaman() - basi) / 5.2
        g.x, g.y, g.egim = bas_x - 0.86 * t, my + 0.22 + 0.10 * t, 16 - 6 * t
        local degdi = g.x < mx + 0.62
        if degdi then
            local guc = math.min(1, (mx + 0.62 - g.x) / 0.4)
            if zaman() - son_isirik > 0.24 then
                son_isirik = zaman()
                ogutucu_sicrat("ogutucu", 1.0 + guc * 1.3)
                salla(0.22 + guc * 0.35, 0.3)
            end
            if zaman() - ciglik > 1.5 then
                ciglik = zaman()
                ses("Human_0_Scream_" .. math.random(0, 2) .. ".wav", 1.0)
            end
            bas_yon, bas_egim = math.sin(zaman() * 9) * 9 * guc, -30 + math.sin(zaman() * 13) * 7 * guc
        end
        if t > 0.80 and not karardi then
            karardi = true
            karart(1, 0.9)
        end
        adam_basinda()
        yerlestir()
        if t >= 1 then break end
        adim()
    end
    karart(1, 0.1)
    for i = 1, 5 do
        if not gec then ogutucu_sicrat("ogutucu", 1.5) end
        dur(0.28)
    end
    ses_kapat(kalp_sesi, 0.6)
    dur(1.2)

    cekiyor = false
    makineyi_ayarla(calisiyordu)
    kamera_birak()
    for _, ad in ipairs({ "govde", "bacak 1", "bacak 2" }) do nesne_sil(ad) end
    isik("Yuz isigi", 0)
    yazi(" ", 0.01)
    gorev()
    sahne_izlendi = true
end

-- yandi: iple degil, kendi atesinde bayildi
local function yakalandi(yandi)
    yakalaniyor = true
    local bicak, pompali, sise = silah_var("Knife"), silah_var("Remington870"), sise_sayisi()
    kontrol(false)
    ses("vurgu.wav", 0.9, 0.9)
    if yandi then
        boguluyor = true
        silahlari_al()
        durus(-1.3, 50, -8, 0.8)
        ses("darbe.wav", 0.8)
        karart(1, 1.6)
        bekle(2)
    elseif ASAMALAR[asama].balta or npc_surunuyor(adam) then baltayla()
    else
        iple_bog()
        ip_ver(adam, false)
    end
    hak = hak - 1
    if hak <= 0 then
        if npc_yasiyor(adam) and npc_surunuyor(adam) then bitis("KOTU SON", "Bacaklari yoktu. Yine de yetisti.", HAK .. " hakkin da bitti.", "R  -  bastan dene")
        elseif npc_yasiyor(adam) and not npc_baygin(adam) then
            et_odasi()
            bitis("KOTU SON", "Katil seni ogutucuye atti.", HAK .. " hakkin da bitti.", "R  -  bastan dene")
        else bitis("YANDIN", "Kendi atesinde kaldin.", HAK .. " hakkin da bitti.", "R  -  bastan dene") end
        while not basildi("R") do bekle() end
        yeniden_baslat("ev") -- Eve giris bir daha oynanmaz
        bekle(10)
    end
    karart(1, 0.2)
    bekle(1.6)
    if npc_yasiyor(adam) and not npc_baygin(adam) and npc_durum(adam) ~= "kalkiyor" then salin() end
    can(100)
    uyan()
    bekle(1.2)
    karart(0.3, 1.5)
    bekle(1.5)
    durus(0, 0, 0, 1.6)
    karart(0, 1.6)
    bekle(1.5)
    kontrol(true)
    yakalaniyor = false
    if yandi then yazi(hak == 1 and "Her yerim yaniyor... Bir daha dayanamam. (Son hakkin)" or "Yaniyordum... Nasil sag kaldim? (Kalan hak: " .. hak .. ")", 4)
    else yazi(hak == 1 and "Yine bu oda... Bir daha yakalarsa beni oldurur. (Son hakkin)" or "Yine bu oda... Beni oldurmedi, sadece bayiltti. (Kalan hak: " .. hak .. ")", 4) end
    if bicak then bicagi_koy() end
    if pompali then pompaliyi_koy() end
    siseleri_koy(sise)
    if sise > 0 and not pompali then
        bekle(4.2)
        yazi("Siselerimi almis. Buldugum yere geri koymustur.", 4)
    elseif bicak or pompali then
        bekle(4.2)
        yazi(pompali and "Silahlarimi almis. Pompaliyi yine depoya koymustur." or "Bicagimi almis. Aldigim yere geri koymustur.", 4)
    end
end

local GORDU = { "gordu.wav", "gordu2.wav", "gordu3.wav" }
local gordu_sira, gordu_an = 0, -100
local function gordu_sesi()              -- Her seferinde baska; hemen ardindan yine gorurse calmaz
    if zaman() - gordu_an > 12 then
        gordu_sira = gordu_sira % #GORDU + 1
        ses(GORDU[gordu_sira], 0.85)
    end
    gordu_an = zaman()
end

local function avciyi_izle()
    local nefes = ses_dongu("nefes.wav", 0)
    ses_takip(nefes, adam, 0, NEFES_MENZIL)
    local kovalama, once, ilk = nil, "devriye", true
    local yardim_an
    salin()
    while npc_yasiyor(adam) and not gidiyor do
        local durum, _, uzaklik = avci_durum(adam)
        if durum == "kovaliyor" and once ~= "kovaliyor" then
            gordu_sesi()
            kovalama = muzik("kovala", 0.45)
            if ilk and not silah_var("Remington870") then yazi("Kos! Ya da kafasina bir sey firlat! (G)", 3.5) end
            ilk = false
        elseif durum ~= "kovaliyor" and kovalama then
            ses_kapat(kovalama, 3)
            kovalama = nil
        end
        if durum == "supheli" and once == "devriye" then
            local x, y, z = npc_konum(adam)
            ses_yer("homurtu.wav", x, y + 1.6, z, 0.45, 0.95 + math.random() * 0.1)
        end
        once = durum or once
        local _, adam_y = npc_konum(adam)
        local _, benim_y = oyuncu()
        local ayni_kat = adam_y and math.abs(adam_y - benim_y) < 1.6
        local soluk = NEFES[durum] or NEFES.devriye
        ses_takip(nefes, adam, soluk[1], NEFES_MENZIL)
        ses_hiz(nefes, soluk[2])
        if ayni_kat and uzaklik and uzaklik < 5 and not kovalama then kalp_baslat(math.max(0, math.min(1, (5 - uzaklik) / 3.5))) elseif not ayni_kat or not uzaklik or uzaklik > 6.5 or kovalama then kalp_durdur(2) end
        if durum == "kovaliyor" and yardim > 0 and uzaklik and uzaklik < 3 and ayni_kat and not yakalaniyor and zaman() > (yardim_an or 0) and avci_sersemlet(adam, 3.4) then
            yardim, yardim_an = yardim - 1, zaman() + 20
            local x, y, z = npc_konum(adam)
            ses_yer("cam.wav", x, y + 1.6, z, 0.8, 1.15)
            yazi("- HEY! BURAYA BAK! ... Kurtardiklarimdan biri ona sise firlatti. KOS!", 3.5)
        end
        if yakaladi(adam) then
            if kovalama then ses_kapat(kovalama, 1.5) kovalama = nil end
            kalp_durdur(1)
            yakalandi()
            once = "devriye"
        end
        bekle(0.08)
    end
    if kovalama then ses_kapat(kovalama, 1.5) end
    kalp_durdur(2)
    ses_kapat(nefes, 0.5)
    if gidiyor then return end
    bekle(1.2)
end

-- Dusunce bayilir, sonra baska biri olarak kalkar
local isik_var = true
local function karanlik()
    ses("trafo.wav", 0.7, 0.8)
    titret("Koridor", 0.5, 0.95)
    sebeke(false, "Far", "Gosterge", "Yuz isigi", "Parmaklik", "Sekil isigi", "Kilit isigi", "Tasma", "Televizyon", "Dis", "Ay", "Pano")
    ses("agir_kilit.wav", 0.6, 0.7)
    isik_var = false
end

-- Isigi kendi sondurmez: kilere yurur, salteri indirir. Biz de kaldirabiliriz, bir sure sonra yine gelir.
function salteri_bekle()
    local x, y, z = table.unpack(PANO)
    local sira, anlatti = zaman() + 4, 0
    while npc_yasiyor(adam) and not gidiyor do
        if isik_var then
            if avci_isi(adam) == "bitti" then
                avci_is(adam)
                ses_yer("agir_kilit.wav", x, y, z, 1.0, 0.8)
                karanlik()
                anlatti = anlatti + 1
                if not yakalaniyor and anlatti <= 2 then yazi("Salteri indirdi. F: fener. Kilere inip isigi geri acabilirim.", 4.5) end
                nokta("salter", "Salteri kaldir", x, y, z - 0.12, 2.2)
            elseif not avci_isi(adam) and zaman() > sira and not yakalaniyor and not npc_baygin(adam) and avci_durum(adam) == "devriye" then
                avci_avla(adam)          -- Once isik, sonra av
                avci_is(adam, x, ZEMIN, z - 0.62, x, y, z - 0.08, 1.3)
                if anlatti == 0 then yazi("Kilere gidiyor... Salter orada. Isiklari sondurecek!", 4) end
            end
        elseif kullanildi("salter") then
            nokta_sil("salter")
            ses("Wire_Connect.wav", 1.0, 0.6)
            sebeke(true)
            isik_var = true
            sira = zaman() + ISIK_RAHAT + kurtulan * 15      -- Kurtardiklarin salteri bekler
            yazi("Isik geldi. Ama yine gelip indirecek.", 3.5)
        end
        bekle(0.05)
    end
    nokta_sil("salter")
    if not isik_var then sebeke(true) isik_var = true end
end

local function fisek_ekle(sayi)   -- Alinmis kutunun yerine yenisi
    esya("SHOTGUN_SHELLS", 38.35, 35.025, 39.35, 50, 0.06, math.ceil(sayi / 2))
    esya("SHOTGUN_SHELLS", 36.55, 30.4, 30.7, 70, 0.06, math.floor(sayi / 2))
end

-- Yerde yatarken bir an her yer kararir, isik geldiginde basi artik insan basi degildir
function kecilestir()
    local x, y, z = oyuncu()
    local ax, ay, az = npc_konum(adam)
    local yakin = math.abs(ay - y) < 2 and (ax - x) ^ 2 + (az - z) ^ 2 < 64
    ses("trafo.wav", 0.8, 0.7)
    if yakin then karart(1, 0.06) bekle(0.3) end
    if not maske_takili then
        maske_takili = true
        nesne_sil("keci basi")
        npc_tak(adam, "KATIL_KECI", "bas")
        npc_tak(adam, "KATIL_GOZ", "bas", 0, 0, 0, 0, 0, 1, 1.0, 0.12, 0.02)
    end
    ses("korku.wav", 0.7, 0.8)
    if yakin then bekle(0.25) karart(0, 0.35) end
end

-- Yeni hali: baltasi ya da basi. dustu: olulerden degil, onu yere serdigim icin
function asama_ver(yeni, dustu)
    asama = yeni
    local a = ASAMALAR[asama]
    adami_sal()
    gucunu_topla()
    ses("korku.wav", 0.55, 0.85)
    fisek_ekle(a.fisek or 0)
    if a.balta then harita_sil("wooden axe 1") end
    if a.keci then paralel(salteri_bekle) end
    if a.keci then yazi("Bu... artik insan degil.", 3.5) else yazi("Baltasi elinde. Kapi kapatmak artik yetmez.", 4) end
    paralel(function()
        bekle(4.5)
        if dustu then ev_sahibi(a.keci and { "Onu iki kere yere serdin.", "Artik bir yuze ihtiyaci yok." } or { "O kadar kolay mi sandin? O benim.", "Baltasini geri veriyorum. Bir daha o kadar uzun yatmaz." }) end
        if not a.keci then yazi("Kiler ve depoda biraz daha fisek olmali.", 4) end
    end)
end

local function dususleri_izle()
    local ilk, sonra = true, true
    while npc_yasiyor(adam) and not gidiyor do
        while npc_yasiyor(adam) and not npc_baygin(adam) do bekle(0.1) end
        if not npc_yasiyor(adam) or gidiyor then break end
        ses("vurgu.wav", 0.5, 0.8)
        paralel(function()
            bekle(1.4)
            if son_oyun and sonra then
                sonra = false
                yazi("Simdi! Catidaki ogutucuye. E ye basili tut, surukle.", 5)
            elseif ilk then
                yazi("Dustu... Ama hala nefes aliyor.", 3)
                bekle(3.4)
                yazi(cati_acik and "Catidaki ogutucu! Oradan kalkamaz. (E ye basili tut: surukle)" or "Catida bir ogutucu var. Kilidini acarsam onu oraya surukleyebilirim.", 4.5)
                bekle(5)
                if npc_baygin(adam) and silah_var("Knife") then yazi("Bacaklarini kesersem kalksa da kosamaz.", 4) end
            else yazi(baygin_suresi() < 25 and "Dustu! Ama birazdan kalkar. KAC!" or "Yine dustu. Bu sefer daha cabuk kalkacak.", 3) end
            ilk = false
        end)
        local uyari, esik, yeni = false, math.min(9, baygin_suresi() * 0.35), nil
        local tuzaktan = kandirdi        -- Tuzaktan sonraki bir bayilma mi
        while npc_baygin(adam) do
            local kalan = npc_baygin(adam)
            if kalan < 0.7 and not yeni then      -- Kalkmadan once ne olacagi belli
                yeni = (tuzaktan or fark >= 2) and 3 or (kandirdi or fark >= 1) and 2 or 1
                if yeni == 3 and asama < 3 then kecilestir() end
            end
            if kalan < esik and not uyari and not kandirdi_an then
                uyari = true
                yazi("Eli kipirdadi... Uyaniyor!", 3)
                ses("homurtu.wav", 0.4, 0.7)
            end
            bekle(0.1)
        end
        while npc_yasiyor(adam) and npc_durum(adam) == "kalkiyor" do bekle() end
        if not npc_yasiyor(adam) or gidiyor then break end
        fark = fark + 1
        kandirdi_an = nil
        fisek_ekle(2)
        if yeni and yeni > asama then asama_ver(yeni, true)
        else
            adami_sal()
            gucunu_topla()
            ses("korku.wav", 0.55, 0.85)
            yazi(npc_surunuyor(adam) and "Bacaklari yok... ve hala geliyor." or "Yine kalkti. Her seferinde daha hizli.", 3.5)
            if kandirdi and not tuzaktan then paralel(function() bekle(3.7) ev_sahibi({ "O kadar kolay mi sandin? O benim.", "Bir daha o kadar uzun yatmaz." }) end) end
        end
    end
end

-- Her ceset Ev Sahibinin kolesine bir hediye. Hediyeyi gorunmedigi bir anda alir
HEDIYE = {
    [2] = { "Iki olu. Kolem calistigini gordu.", "Ona baltasini geri veriyorum. Kapilar artik onu tutmaz." },
    [3] = { "Bes olu. Ev doymaya basladi.", "Ona gercek yuzunu veriyorum. Isigi da hic sevmez." },
}
function asamalari_izle()          -- Olulerle gelen haller. Ayaktayken ve gozumuzun onunde degil
    while npc_yasiyor(adam) and not gidiyor and ASAMALAR[asama + 1] do
        local yeni = son_oyun and #ASAMALAR or asama + 1
        if (son_oyun or olu_sayisi() >= ASAMALAR[yeni].olu) and not yakalaniyor and not npc_baygin(adam) then
            bekle(2.5)
            if not son_oyun then ev_sahibi(HEDIYE[yeni]) end
            local bekleme = zaman() + 25
            while npc_yasiyor(adam) and not gidiyor and asama < yeni do
                local durum, _, uzaklik = avci_durum(adam)
                if not npc_baygin(adam) and npc_durum(adam) ~= "kalkiyor" and not yakalaniyor and (durum == "devriye" or durum == "ariyor") and (zaman() > bekleme or not uzaklik or uzaklik > 7) then break end
                bekle(0.2)
            end
            if not npc_yasiyor(adam) or gidiyor then return end
            if asama < yeni then asama_ver(yeni) end
        end
        bekle(0.3)
    end
end

-- Oyun bitmeden ogutucuye giremez: makinenin onunde uyanir. Ilki tuzak, ondan sonra bambaska biridir.
function makine_bekcisi()
    while npc_yasiyor(adam) and not son_oyun and not gidiyor do
        local x, y, z = npc_konum(adam)
        if kandirdi and npc_baygin(adam) and y > CATI - 0.7 and math.sqrt((x - MAKINE[1]) ^ 2 + (z - MAKINE[3]) ^ 2) < 4.2 then
            -- Tuzaktan sonra suresi kadar yatar, ama makine onu almaz
            makineyi_ayarla(false)
            nokta_sil("makine")
            ses("trafo.wav", 0.6, 0.9)
            yazi("Ev Sahibi makinenin elektrigini kesti. Son oyundan once onu alamam.", 4)
            while npc_yasiyor(adam) and not son_oyun and (npc_baygin(adam) or npc_durum(adam) == "kalkiyor") do bekle(0.1) end
            makineyi_ayarla(false)
        elseif npc_baygin(adam) and y > CATI - 0.7 and math.sqrt((x - MAKINE[1]) ^ 2 + (z - MAKINE[3]) ^ 2) < 4.2 then
            local ilk = not kandirdi
            kandirdi, kandirdi_an = true, zaman()
            makineyi_ayarla(false)
            nokta_sil("makine")
            ses("vurgu.wav", 1.0, 0.8)
            ses("trafo.wav", 0.6, 0.9)
            avci_uyandir(adam, 0.8)
            salla(0.25, 0.5)
            yazi(ilk and "Bilegimi tuttu! UYANDI!" or "Yine ayni yerde uyandi!", 2.5)
            while npc_yasiyor(adam) and (npc_baygin(adam) or npc_durum(adam) == "kalkiyor") do bekle(0.1) end
            bekle(4)
            makineyi_ayarla(false)
        end
        bekle(0.1)
    end
end

function oyunun_sonunu_bekle()      -- Dort sigorta takilinca. Kimse kalmadiysa ve sigorta yetmiyorsa ev kendisi acar
    while (takili < SIGORTA_GEREK and (kalan_kurban() > 0 or verilen >= SIGORTA_GEREK)) or yakalaniyor do
        if not npc_yasiyor(adam) or gidiyor then return end
        bekle(0.3)
    end
    bekle(1.5)
    ses("trafo.wav", 0.7, 0.7)
    salla(0.1, 1.2)
    ev_sahibi(takili >= SIGORTA_GEREK and { "Makinem uyandi. Bunu kimse yapmamisti.", "Son oyun: kolem ve sen. Biriniz iceri girecek." }
        or { "Kimse kalmadi. Citayi gercekten yukselttin.", "Son oyun: kolem ve sen. Makineye elektrik verdim.", "Biriniz iceri girecek." })
    son_oyun = true
    avci_bayilma(adam, BAYGIN_SON)
    fisek_ekle(8)
    paralel(function() bekle(5) if npc_yasiyor(adam) then yazi("Onu catiya cekmeliyim: ogutucunun yaninda bayiltirsam yetisirim.", 5) end end)
    ses("vurgu.wav", 0.6, 0.7)
    while npc_yasiyor(adam) and not gidiyor do      -- Artik saklanmak yok: yerini bilir
        local x, y, z = oyuncu()
        if not yakalaniyor and not npc_baygin(adam) and avci_durum(adam) == "devriye" then gurultu(x, y + 1, z, 60) end
        bekle(18)
    end
end

-- Kalktiktan sonra evdekileri de avlar. Onun oldurdugu benim hanemden gider, onu da guclendirir.
local function avini_calar()
    local sayilan, sira, hedef, vazgecti = {}, zaman() + 25, nil, {}
    while npc_yasiyor(adam) and not gidiyor do
        for i, k in ipairs(kurbanlar) do
            if not sayilan[i] and not npc_yasiyor(k) and npc_kim_oldurdu(k) == adam then
                sayilan[i] = true
                onun_avi = onun_avi + 1
                gucunu_topla()
                local _, y = npc_konum(k)
                ses_yer("GoreSplat.wav", npc_konum(k))
                if not yakalaniyor and not tv_mesgul then yazi(onun_avi == 1 and "Kurtardigim birini yakaladi... Her olu onu guclendiriyor." or "Birini daha yakaladi, " .. kat_adi(y) .. ".", 4) end
            end
        end
        local a = ASAMALAR[asama]
        if hedef and not avci_av(adam) then
            if npc_yasiyor(hedef) then      -- Kilitli kapinin arkasinda: baskasina bakar
                vazgecti[hedef] = zaman() + 60
                if avci_durum(adam) == "devriye" then sira = zaman() + 1.5 end
            end
            hedef = nil
        end
        if a.avlar and zaman() > sira and not yakalaniyor and avci_durum(adam) == "devriye" and not avci_av(adam) and not avci_isi(adam) then
            local aday = {}
            local _, ay = npc_konum(adam)
            for _, k in ipairs(kurbanlar) do
                local x, y = npc_konum(k)
                if npc_yasiyor(k) and kurtuldu[k] and k ~= bagli and y > BODRUM + 1.2 and x and zaman() > (vazgecti[k] or 0) and (cati_acik or y < CATI - 0.7) then
                    aday[#aday + 1] = k
                    if math.abs(y - ay) < 1.5 then aday[#aday + 1] = k aday[#aday + 1] = k end   -- Once kendi katindakiler
                end
            end
            if #aday > 0 then
                hedef = aday[math.random(#aday)]
                avci_avla(adam, hedef)
            end
            sira = zaman() + a.avlar * 1.6 * (0.8 + math.random() * 0.4)
        end
        bekle(0.3)
    end
end

local function ipuclari()
    bekle(7)
    if not yakalaniyor and not silah_var("Remington870") then yazi("Ayak sesi... O hala burada. Beni gormemeli, duymamali.", 4.5) end
    bekle(6)
    if not yakalaniyor and not silah_var("Remington870") then yazi("CTRL ile comel, C ile yavas yuru. Dolaplara E ile saklan.", 6) end
    bekle(8)
    if not yakalaniyor and not silah_var("Remington870") then yazi("G ye basili tut, birak: esyayi firlatirsin. Sesine gider.", 6) end
end

-- 5. Av ---------------------------------------------------------------------

local function av()
    paralel(avciyi_izle)
    paralel(dususleri_izle)
    paralel(asamalari_izle)
    paralel(makine_bekcisi)
    paralel(oyunun_sonunu_bekle)
    paralel(olenleri_izle)
    paralel(avini_calar)
    paralel(ipuclari)
    can(100)
    iyiles(6, 5)
    local av_bitti = false
    paralel(function()   -- Kendi atesinde kalmak
        while not av_bitti do
            if can() <= 0 and not yakalaniyor and not gidiyor then yakalandi(true) end
            bekle(0.05)
        end
    end)
    paralel(function()
        while sise_sayisi() == 0 do bekle(0.3) end
        yazi("Molotof. Sol tusa basili tut, birak: firlatirsin.", 4.5)
        bekle(5)
        if not yakalaniyor then yazi("Atesten gecemez. Ama bana da acimaz, uzaktan atayim.", 4.5) end
    end)
    paralel(function()
        while not silah_var("Remington870") do bekle(0.3) end
        pompali_bulundu = true
        gucunu_topla()
        if not npc_yasiyor(adam) then return end
        ses("korku.wav", 0.5)
        yazi("Pompali. Ama fisek az, o da kolay dusmez. (Q: silah degistir)", 5)
    end)
    while kilitli("Kirmizi oda kapisi") do bekle(0.2) end
    if not silah_var("Knife") and kurtulan == 0 then
        gorev("Gorunmeden bir silah bul")
        while not silah_var("Knife") and not silah_var("Remington870") and kurtulan == 0 do bekle(0.2) end
    end

    local son_sayi = -1
    while npc_yasiyor(adam) and not tarti_tamam do
        local sayi, y = kalan_kurban()
        local baygin = npc_baygin(adam)
        local metin
        if baygin and son_oyun then metin = (cati_acik and "O baygin: catidaki ogutucuye surukle" or "O baygin: once cati kilidini ac") .. (baygin < 9 and "  -  uyanmak uzere!" or "")
        elseif son_oyun then metin = "Son oyun: onu catiya cek, bayilt, ogutucuye at"
        elseif sigorta >= SIGORTA_GEREK then metin = "Sigortalari bodrumdaki panoya tak"
        elseif baygin and not kandirdi and cati_acik then metin = "O baygin: catidaki ogutucuye surukle"
        else metin = sayi .. " kisi bagli: oyununu kazan ya da kolunu cek" end
        if not (baygin and son_oyun) then
            metin = metin .. string.format("  -  kapi %d/%d kg", math.floor(ogutucu_durum("ogutucu")), HEDEF_KG)
            if not son_oyun then metin = metin .. "  -  sigorta " .. sigorta .. "/" .. SIGORTA_GEREK end
            if not silah_var("Remington870") then metin = metin .. "  -  pompaliyi bul" end
            if not cati_acik then metin = metin .. "  -  cati kilidi " .. sekil_takili .. "/3" end
        end
        if not yakalaniyor then gorev(metin) end
        if sayi ~= son_sayi then
            son_sayi = sayi
        end
        bekle(0.4)
    end
    gorev()
    av_bitti = true
    return tarti_tamam
end

-- Tuneller: ilk gorulende nasil girilecegini soyler -------------------------

local TUNELLER = {
    { 23.2, 27.8, 25.9, 31, ZEMIN }, { 36.2, 25, 38.8, 28, ZEMIN },
    { 28.5, 28.6, 30, 30.8, UST }, { 26.5, 32.85, 28.4, 34.6, UST }, { 26.5, 36.9, 28.6, 38.6, ZEMIN },
}
function tuneller()
    while true do
        for _, t in ipairs(TUNELLER) do
            if alanda(t[1], t[2], t[3], t[4], t[5]) then
                yazi("Bir gecit var. CTRL ile egilip icinden gec. O adam buraya sigmaz.", 5)
                return
            end
        end
        bekle(0.3)
    end
end

-- 6. Araba ile gidis ---------------------------------------------------------

local function arabaya_bin()
    local x, y, z, _, _, dx, dz = yolda(ARABA_YERI)
    nokta("araba", "Arabaya bin", x + dz * 1.0 + dx * 0.1, y + 0.8, z - dx * 1.0 + dz * 0.1, 40)
    gorev("Arabaya bin")
    araba_isiklari()
    isiklari_tasi(x, y, z, dx, dz)
    isik("Far", 0)     -- Park halinde sonuk, motor calisinca yanar
    isik("Gosterge", 0)
    while not kullanildi("araba") do bekle() end
    nokta_sil("araba")
    gorev()
end

-- final: calan muzik hic susmaz. Kapidan sonra tizleri kisilir, final alttan gelir, olcu basinda motorla birlikte patlar.
-- Finalin buyuk vurusu bitis yazisiyla ayni anda
local baskin_muzigi
local FINAL_VURUS = 10.08          -- Patlamadan buyuk vurusa kac saniye

local function gidis(baslangic_yeri, sozler, final)
    gidiyor = true
    kontrol(false)
    ses("araba_kapi.wav", 0.9)
    local bindi, karanlik = zaman(), 3.1
    if final then
        local _, sure = muzik_gecis(baskin_muzigi or 0, "muzik_baskin_son", 1.0, 2.5)
        karanlik = sure or karanlik
    end
    karart(1, 0.35)
    if adam and npc_yasiyor(adam) then npc_sil(adam) end -- Polis noktasindan baslayinca katil hic yok
    bekle(0.9)
    silahlari_al()
    ses("araba_kapi_kapat.wav", 0.8)
    while zaman() - bindi < karanlik - 1.5 do bekle() end
    ses("araba_calis.wav", 0.8)
    while zaman() - bindi < karanlik do bekle() end

    araba_isiklari()
    araba_kur("araba", ARABA, baslangic_yeri)
    local d, hiz, once, basi = baslangic_yeri, 0, zaman(), zaman()
    araba_sur("araba", d, 0, 0, true)
    kamera_bagla("araba", SURUCU[1], SURUCU[2], SURUCU[3], 0, 170, 32)
    isik("Far", 1)
    isik("Gosterge", 1)
    local yol_sesi, motor = ses_dongu("araba_ici.wav", 0), ses_dongu("araba_rolanti.wav", 0.3)
    karart(0, final and 0.5 or 1.6)
    paralel(function()
        bekle(1.8)
        for _, soz in ipairs(sozler) do
            yazi(soz, 3.4)
            bekle(3.8)
        end
    end)
    local bitiyor = false
    while zaman() - basi < 14 and d > 3 do
        local gecen = zaman() - once
        once = zaman()
        hiz = math.min(final and 7.6 or 10.5, hiz + 2.2 * gecen)
        d = d - hiz * gecen
        isiklari_tasi(araba_sur("araba", d, 0, hiz / 10.5, true))
        ses_seviye(yol_sesi, math.min(1, hiz / 9) * 0.55)
        ses_seviye(motor, 0.1 + (1 - hiz / 10.5) * 0.3)
        if not bitiyor and (zaman() - basi > 11.5 or d < (final and 18 or 24)) then
            bitiyor = true
            karart(1, 2)
        end
        bekle()
    end
    karart(1)
    ses_kapat(yol_sesi, 3)
    ses_kapat(motor, 3)
    if not final then bekle(0.8) end
    while final and zaman() - basi < FINAL_VURUS do bekle() end
end

local function son(ad, satir)
    local sure = zaman() - baslangic
    local metin = baslangic > 0 and string.format("Sure: %d:%02d", math.floor(sure / 60), math.floor(sure % 60)) or ""
    bitis("BOLUM 1 BITTI  -  " .. ad, satir, metin, "R  -  bastan oyna")
    while not basildi("R") do bekle() end
    yeniden_baslat()
    bekle(10)
end

-- 7. Son 1: kirli is ----------------------------------------------------------

local function kirli_is()
    local sayi = kalan_kurban()
    arabaya_bin()
    sayi = kalan_kurban()
    local pesimde = npc_yasiyor(adam)
    gidis(ARABA_YERI, pesimde and { "O hala o evde. Ama ben degilim.", "Bir gun geri donecegim." } or { "Polis yok. Ceset yok. Sadece bir kova kiyma.", sayi > 0 and "Birkaci yasiyor. Anlatsalar da kimse inanmaz." or "Kimse kalmadi." })
    son("KIRLI IS", "Sen " .. benim_avim() .. "  -  o " .. onun_avi .. "  -  kurtulan " .. kurtulan .. (pesimde and "   Bedelini odedin. O hala orada." or "   Bu isin baska sonlari da var."))
end

-- 8. Son 2: polisle catisma -----------------------------------------------------

local SILAH = "P90"                -- Polisin silahi: "P90" ya da "Glock"
local ISABET, HASAR = 0.43, 6      -- Polisin nisani (0 - 1) ve bir merminin goturdugu can
local polisler = {}

local function kalan_polis()
    local sayi = 0
    for _, p in ipairs(polisler) do if savasiyor(p.kisi) then sayi = sayi + 1 end end
    return sayi
end

local function polis_gelir(x, y, z, yon, bekler)
    local model = #polisler % 2 == 0 and "SwatMavi" or "SwatPompali"
    polisler[#polisler + 1] = { kisi = polis(0, x, y, z, yon, bekler, ISABET, HASAR, model, "Swat", SILAH), bekler = bekler }
end

local EV_KAPISI = { 41.6, 31.05, 36.0 }        -- Kapinin onu
local EV_ICI = { 38.5, 31.4, 36.2 }           -- Kapinin arkasi

local function evde(x, z) return x > 18 and x < 39.9 and z > 23.4 and z < 40.6 end

-- Telsiz konusmalari. Ses polisin uzerinden gelir, duvar arkasindan boguk duyulur
local TELSIZ = {
    yolda = { "telsiz_supheli.wav", "telsiz_vardik.wav" },
    catisma = { "telsiz_ilerle.wav", "telsiz_sikistim.wav", "telsiz_silahli.wav", "telsiz_cinayet.wav" },
    vurulan = { "telsiz_vuruldum.wav", "telsiz_kurtarma.wav" },
    son = { "telsiz_hava.wav" }
}
local telsiz_sira = {}
local function telsiz(tur, x, y, z, guc)
    telsiz_sira[tur] = (telsiz_sira[tur] or 0) % #TELSIZ[tur] + 1
    ses_koy(ses(TELSIZ[tur][telsiz_sira[tur]], 0), x, y + 1.3, z, guc or 1, 40, true, 0.4)
end

local function en_yakin_polis(olu)       -- olu: yerde yatanlarin en yakini
    local ox, oy, oz = oyuncu()
    local en, ex, ey, ez = 1e9
    for _, p in ipairs(polisler) do
        local x, y, z = npc_konum(p.kisi)
        if x and savasiyor(p.kisi) ~= (olu or false) then
            local u = (x - ox) ^ 2 + (z - oz) ^ 2 + ((y - oy) * 3) ^ 2
            if u < en then en, ex, ey, ez = u, x, y, z end
        end
    end
    return ex, ey, ez
end

-- Oyuncu hangi taraftaysa polis de kapidan gecip o tarafa gelir. Arabadakiler sirayla girer.
local function polisleri_yonlendir(iceri_say)
    local x, _, z = oyuncu()
    local icerde = evde(x, z)
    local gelen = 0
    for _, p in ipairs(polisler) do
        if savasiyor(p.kisi) then
            local px, _, pz = npc_konum(p.kisi)
            local yol = "yok"
            if evde(px, pz) ~= icerde then yol = icerde and "gir" or "cik" end
            if p.bekler and gelen >= iceri_say then yol = "bekle" end
            if yol ~= "bekle" then gelen = gelen + 1 end
            if yol ~= p.yol and yol ~= "bekle" then
                p.bekler = false
                p.yol = yol
                local a, b = EV_KAPISI, EV_ICI
                if yol == "gir" then polis_yol(p.kisi, { a[1], a[2], a[3], b[1], b[2], b[3] })
                elseif yol == "cik" then polis_yol(p.kisi, { b[1], b[2], b[3], a[1], a[2], a[3] })
                else polis_yol(p.kisi, {}) end
            end
        end
    end
end

local SIREN_SESI, SIREN_MENZIL, SIREN_UZAK = 2.2, 170, 105 -- SIREN_UZAK: ilk duyuldugunda kac metre otede

local function baskindan_once()
    -- Siren birinci kamyonun ustunde: uzaktan gelir, evin icinde boguk duyulur, kamyon durunca susar
    local siren = ses_dongu("siren.wav", 0)
    local sx, sy, sz, son_uzaklik
    local function siren_yeri(x, y, z, gecen)
        sx, sy, sz = x, y + 2.6, z
        ses_koy(siren, sx, sy, sz, SIREN_SESI, SIREN_MENZIL, true, 0.45)
        local ox, _, oz = oyuncu()
        local uzaklik = math.sqrt((x - ox) ^ 2 + (z - oz) ^ 2)
        if son_uzaklik and gecen > 0 then ses_hiz(siren, math.max(0.93, math.min(1.07, 1 + (son_uzaklik - uzaklik) / gecen / 340))) end
        son_uzaklik = uzaklik
    end
    baskin_muzigi = muzik("muzik_baskin", 0.6, 7)
    paralel(function()
        local bx, by, bz, _, _, dx, dz = yolda(0, 1.5)
        local d, once = -SIREN_UZAK, zaman()
        while d < 1 do
            bekle()
            local gecen = zaman() - once
            once = zaman()
            d = d + 15 * gecen
            siren_yeri(bx + dx * d, by, bz + dz * d, gecen)
        end
    end)
    bekle(SIREN_UZAK / 15 - 2)
    bekle(2)
    yazi("Siren... Biri polisi aramis!", 3)

    -- Iki SWAT kamyonu yoldan gelir, icinden inenler yaninda bekler
    local gelen = 0
    for i, dur in ipairs({ YOL_SONU - 11.5, YOL_SONU - 19 }) do
        local ad, yan = "polis " .. i, i == 1 and 1.5 or -1.4
        araba_kur(ad, "ARAC_SWAT", 0, yan)
        paralel(function()
            local d, once = 12 - i * 11, zaman()
            while d < dur do
                local gecen = zaman() - once
                once = zaman()
                d = math.min(dur, d + (math.min(15, math.sqrt(math.max(0, 7 * (dur - d)))) + 0.15) * gecen)
                local x, y, z = araba_sur(ad, d, yan, 0.6)
                if i == 1 then isik_koy("Polis 1", x, y + 2.75, z) siren_yeri(x, y, z, gecen) end
                bekle()
            end
            araba_sur(ad, dur, yan, 0)
            local x, y, z, yon = yolda(dur, yan)
            engel(x, y + 1.2, z, 2.5, 2.4, 6.0, yon)
            if i == 1 then
                ses_hiz(siren, 1)
                paralel(function() bekle(2.2) ses_kapat(siren, 0.7) end)
            end
            bekle(0.6)
            ses("araba_kapi.wav", 0.35)
            for a = 1, 12 do araba_kapilari(ad, a / 12) bekle(0.03) end
            for _, taraf in ipairs({ 1.85, -1.85 }) do
                local px, py, pz, pyon = yolda(dur + 0.6, yan + taraf)
                polis_gelir(px, py, pz, pyon, true)
            end
            gelen = gelen + 1
        end)
    end
    local arabalar = { { 44.2, 33.9, 33 }, { 13.8, 34.1, 31.4 }, { 28, 34, 20 }, { 30.4, 34, 44 } }
    for i, p in ipairs(arabalar) do isik_ekle("Polis " .. i, p[1], p[2], p[3], 1, 0.03, 0.02, 17, 9, true) end
    paralel(function()
        local kirmizi = true
        while true do
            for i = 1, #arabalar do
                if kirmizi == (i % 2 == 0) then isik_renk("Polis " .. i, 1, 0.03, 0.02) else isik_renk("Polis " .. i, 0.04, 0.12, 1) end
            end
            kirmizi = not kirmizi
            bekle(0.42)
        end
    end)
    bekle(2)
    silah_ver("Molotov", SISE_POLIS - (silah_var("Molotov") and 0 or 1))
    silah_ver("Remington870", FISEK_POLIS)
    yazi("Hapse girmem. Fisegim az, bosa sikmamaliyim.", 3.5)
    gorev("Saklan ve hazirlan. Kapidan girecekler.")
    while gelen < 2 do bekle(0.1) end
end

local function polis_sonu()
    can(100)
    iyiles(6, 5)
    local oldu = false
    paralel(function()   -- Polisin mermisiyle olmek
        while can() > 0 do bekle(0.05) end
        oldu = true
        kontrol(false)
        gorev()
        durus(-1.3, 58, -6, 0.6)
        salla(0.4, 0.5)
        ses("darbe.wav", 0.9)
        if baskin_muzigi then ses_kapat(baskin_muzigi, 1.8) end
        karart(1, 1.8)
        bekle(2)
        bitis("VURULDUN", "Polis seni vurdu.", "R  -  polisin geldigi andan tekrar dene")
        while not basildi("R") do bekle() end
        yeniden_baslat("polis")
        bekle(10)
    end)

    baskindan_once()

    local function vur(ses_ayari)
        local x, y, z = oyuncu()
        local uzaklik = math.sqrt((x - 40) ^ 2 + (z - 36) ^ 2 + ((y - ZEMIN) * 2) ^ 2)
        ses(ses_ayari, math.max(0.2, 1 - uzaklik / 24))
    end
    for i = 1, 3 do
        if i < 3 then telsiz("yolda", 42.5, ZEMIN, 36, 5) end
        vur("kapi_yumruk.wav")
        yazi(i < 3 and "- POLIS! KAPIYI ACIN!" or "- KAPIYI KIRIN! GIRIYORUZ!", 2.2)
        bekle(3)
    end
    for _, p in ipairs({ { 41.3, 31.05, 36 }, { 41.9, 31.05, 35.2 }, { 42.3, 31.05, 36.7 } }) do polis_gelir(p[1], p[2], p[3], 90, false) end
    bekle(0.4)
    vur("kapi_kirildi.wav")
    kilit_ac("Dis kapisi")
    kapi_ac("Dis kapisi")
    salla(0.15, 0.3)
    ihbar()

    paralel(function()   -- Telsizle yerini birbirlerine soylerler
        local once, sessiz, ihbar_an = kalan_polis(), zaman(), zaman()
        while kalan_polis() > 0 and not oldu do
            bekle(0.3)
            local kalan = kalan_polis()
            if zaman() - ihbar_an > 11 then ihbar() ihbar_an = zaman() end
            local tur = kalan < once and "vurulan" or "catisma"
            if zaman() - sessiz > (tur == "vurulan" and 5 or 10) then
                if tur == "vurulan" then bekle(1.2) end
                local x, y, z = en_yakin_polis()
                if x then telsiz(tur, x, y, z) end
                sessiz = zaman()
                once = kalan
            end
            once = math.max(once, kalan)
        end
    end)
    paralel(function()   -- Ses bombasi: oyuncu bagirisi duyar, basini cevirecek zamani olur
        local havada, kor = false, false
        while kalan_polis() > 0 and not oldu do
            local h, _, k = flas()
            if h and not havada then yazi("- FLAS ATIYORUM!   (Basini cevir)", 1.6) end
            if k > 0.5 and not kor then salla(0.12, 0.6) end
            havada, kor = h, k > 0.5
            bekle(0.05)
        end
    end)
    local basi, ikinci = zaman(), false
    while true do
        local kalan = kalan_polis()
        if not ikinci and (kalan <= 5 or zaman() - basi > 45) then   -- Arkadan ucu daha
            ikinci = true
            for _, p in ipairs({ { 42.6, 31.05, 35.4 }, { 43.2, 31.05, 36.5 }, { 43.9, 31.05, 35.6 } }) do polis_gelir(p[1], p[2], p[3], 90, false) end
            ihbar()
            yazi("- Ates ediyor! Destek, iceri!", 2.5)
        elseif kalan == 0 then break end
        -- Uc kisi hemen girer, arabadakiler onlar dustukce ya da 9 saniyede bir
        polisleri_yonlendir(3 + math.floor((zaman() - basi) / 7))
        if not oldu then gorev("Polisle catis: " .. kalan .. " kisi kaldi") end
        bekle(0.25)
    end
    gorev()
    do
        local x, y, z = en_yakin_polis(true) -- Cevap veren yok, telsizi hala acik
        if x then telsiz("son", x, y, z, 1.6) end
    end
    bekle(1)
    yazi("- Merkez... ekipten ses yok. Butun birimler oraya!", 3.5)
    bekle(3)
    arabaya_bin()
    gidis(YOL_SONU - 27, { "Daha fazlasi yolda. Gaza bas.", "Artik adimi biliyorlar." }, true)
    son("CATISMA", "Vurulan polis: " .. #polisler .. "  -  kurtulan " .. kurtulan .. "   Bu isin baska sonlari da var.")
end

local function polis_noktasi()   -- Polisin geldigi andan baslamak
    for _, ad in ipairs({ "Kirmizi oda", "Yatak", "Kitaplik", "Calisma", "Mutfak calisma" }) do kilit_ac(ad .. " kapisi") end
    kapi_ac("Ust merdiven kapisi")
    kapi_ac("Merdiven kapisi")
    kapi_ac("Arka koridor kapisi")
    kapi_ac("Hasta kapisi")
    ogutucu_odasi()
    cati_kafesi(true)
    isik("Koridor", 0.95)
    isik("Ust koridor", 0.9)
    silahlari_al()
    silah_ver("Knife")
    silah_ver("Remington870", FISEK_POLIS)
    durus(0, 0, 0, 0)
    oyuncu_koy(22, 31.4, 32, 270, 0)
    kontrol(true)
    karart(0, 1.5)
end

local function korkuyu_izle()
    while true do
        local miktar = 0
        if adam and not boguluyor and not gidiyor and npc_yasiyor(adam) then
            local ax, ay, az = npc_konum(adam)
            local x, y, z = oyuncu()
            if math.abs(ay - y) < 1.6 then -- Ust kattaki sayilmaz
                local uzaklik = math.sqrt((ax - x) ^ 2 + (az - z) ^ 2)
                miktar = math.max(0, math.min(1, (KORKU_UZAK - uzaklik) / (KORKU_UZAK - KORKU_YAKIN)))
            end
        end
        korku(miktar, miktar > 0 and 0.7 or 1.5)
        bekle(0.05)
    end
end

-- SWAT modelleri bir kere hazirlansin: ilk gelenler oyunu takmasin
for _, model in ipairs({ "SwatMavi", "SwatPompali" }) do npc_sil(polis(0, 27, 31.05, 44, 0, true, 0, 0, model, "Swat", SILAH)) end
paralel(function() if SILAH ~= "Glock" then local s = esya(SILAH, 27, 31.05, 44) bekle(1) esya_sil(s) end end) -- Yere dusen ilk silah da oyunu takmasin
harita_alti(28.9)          -- Bodrumun tabani 29.25: bundan asagi dusen son durdugu yere doner
npc_temizle()
kapilari_hazirla()
harita_sil("bull head 1")
nesne("keci basi", "KATIL_KECI", 39.1, 33.05 - 1.50, 29.3444 + 0.05, 0)
for _, ad in ipairs({ "painted wooden chair 5", "painted wooden chair 6", "potted plant 7" }) do harita_sil(ad) end   -- Ogutucuye surukleme yolu acik kalsin
paralel(korkuyu_izle)
isik_ekle("Yuz isigi", 18, 31.05, 32, 1, 0.62, 0.4, 3, 1.4)
isik("Yuz isigi", 0)
if bolum_noktasi() == "" then
    giris()
    baskin()
    cukurlari_ac()
else
    giris_odalari(true)
    araba_park()
    kilitle("Dis kapisi", nil, DIS_KAPI)
    kesme_odasi(true)
    isik("Banyo lamba", 0.55)
    karart(1)
end
if bolum_noktasi() == "polis" then
    polis_noktasi()
    polis_sonu()
end
ogutucu_odasi()
paralel(tartiyi_bekle)
uyanis()
paralel(cati_kilidi)
paralel(tuneller)
if av() then kirli_is() end
bekle(1.5)
yazi("Bitti. Bu sefer kalkamaz.", 3)
bekle(3.2)
if kurtulan > 0 then yazi("Siren sesi... Kurtardiklarimdan biri polisi aramis.", 3) bekle(1.5) end
polis_sonu()
