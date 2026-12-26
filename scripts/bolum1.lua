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
    { 1, 38.30, 34.025, 28.55, 90 },     -- Kirmizi odada masada oturan, hep sonuncu
}

-- Katilin dolastigi yerler. Kapisi kilitli olanlara giremez.
local DEVRIYE = {   -- Hepsinin ortasi bos olmali: esyanin icine konan nokta adami orada tutar
    19.6, 34.025, 32,  23.4, 34.025, 32,  27.6, 34.025, 32,  33.2, 34.025, 32,  33.4, 34.025, 27.4,   -- Ust koridor
    28.3, 34.025, 38.7,  23.6, 34.025, 39.2,  18.8, 34.025, 37.6,  19.6, 34.025, 35.1,  21.4, 34.025, 34.2,   -- Arka koridor, hasta odasi
    35.2, 34.025, 33.6,  30.3, 34.025, 29,  21.4, 34.025, 29.2,  36.2, 34.025, 28.4,  32, 34.025, 34.4,  32.6, 34.025, 38,  36.4, 34.025, 37.2,
    20, 31.4, 32,  26, 31.4, 32,  30.75, 31.4, 34.6,  36.4, 31.4, 36.25,  32, 31.4, 36.4,            -- Alt koridor
    20.9, 31.4, 33.8,                                                                                -- Kesme odasi
    22.2, 31.4, 29,  19.8, 31.4, 25,  29.6, 31.4, 29.6,  28.6, 31.4, 25.4,  33, 31.4, 25.2,  38.2, 31.4, 27.8,   -- Salon, yemek, mutfak
    33.6, 31.4, 32.2,  38.4, 31.4, 32.6,  38.4, 31.4, 30.4,  28.8, 31.4, 34.2,  28.8, 31.4, 37.6,  32.2, 31.4, 38.6,  36.2, 31.4, 38.4,
}
local CATI_DEVRIYE = { 27, 36.65, 32.2,  31.2, 36.65, 30.8,  35.6, 36.65, 32.2 }   -- Kafes acilinca buralara da cikar
local KOVALAMA, KACIS_PAYI = 9.5, 0.75 -- Kesme odasinda bizi gorunce: hizi, kacmak icin kalan saniye
-- Adam vurulunca olmez, bayilir. Hali hem evdeki olulerle hem onu yere sermemizle degisir:
--   1. ip. Ilk bayilmasi uzun surer, ogutucuye suruklenebilir sanirsin. Tam makinenin onunde uyanir: her zaman.
--   2. balta. olu kadar kisi olunce ya da o tuzaktan sonra. Artik cok kisa bayilir, bayiltmak da cok daha zor.
--   3. keci. olu kadar kisi olunce ya da tuzaktan sonra bir kere daha bayiltilinca. Kilere yuruyup salteri indirir.
-- Gercekten oldugu tek yer catidaki ogutucu, onun elektrigi de Ev Sahibinde: herkes olmeden ya da kurtulmadan calismaz.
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
BAYGIN = { 80, 45, 20, 11 }      -- Kacinci bayilmasinda kac saniye yatar. Tuzaktan sonra hep sonuncusu
BAYGIN_SON = 22                  -- Son oyunda: onu ogutucunun yaninda bayiltmaya yeter
TUZAK_GUCU = 1.35                -- Tuzaktan sonra bayiltmak ne kadar zorlasir
ISIK_RAHAT = 45                  -- Isik gelince kac saniye sonra yine salteri indirmeye gider
kandirdi = false                 -- Ogutucunun onunde uyandi
FISEK_ODUL = 2             -- Oldurulenin tasmasindan dusen fisek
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

function televizyonlar()
    for i, tv in ipairs(TVLER) do
        local a = math.rad(tv[5])
        isik_ekle("Televizyon " .. i, tv[2] + math.sin(a) * 0.75, tv[3] + 0.32, tv[4] + math.cos(a) * 0.75, 0.6, 0.82, 1, 3.2, 0.9)
    end
    isik("Televizyon", 0)
    local once, sesler = "kapali", {}
    while true do
        if tv_hal ~= "kapali" and once == "kapali" then
            for i, tv in ipairs(TVLER) do
                ses_yer("tv_acil.wav", tv[2], tv[3] + 0.2, tv[4], 0.8)
                sesler[i] = ses_dongu("tv_karinca.wav", 0)
                ses_koy(sesler[i], tv[2], tv[3] + 0.2, tv[4], 0.3, 9)
            end
        end
        if tv_hal == "kapali" then
            if once ~= "kapali" then
                for i in ipairs(TVLER) do nesne_sil("tv " .. i) ses_kapat(sesler[i], 0.1) end
                isik("Televizyon", 0)
            end
        else
            local kare = "TV_KAR_" .. math.random(2)
            if tv_hal == "ev" then kare = math.random() < 0.88 and "TV_EV_" .. math.random(2) or "TV_EV_3" end
            local guc = (tv_hal == "ev" and 0.62 or 0.5) * (0.85 + math.random() * 0.3)
            for i, tv in ipairs(TVLER) do
                nesne("tv " .. i, kare .. "_" .. tv[1], tv[2], tv[3], tv[4], tv[5], tv[6])
                nesne_parla("tv " .. i, guc, guc, guc)
            end
            isik("Televizyon", guc * 1.2)
        end
        once = tv_hal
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

-- Yaklasinca durup bekler. Kilit boynunun onunde, acarken disliler tikirdar: adam yakindaysa duyar.
function tasmalari_izle()
    isik_ekle("Tasma isigi", 0, 0, 0, 1, 0.84, 0.62, 1.8, 1.2)
    isik("Tasma isigi", 0)
    local anlatti = false
    while npc_yasiyor(adam) and not gidiyor do
        local px, py, pz = oyuncu()
        local kisi, uzak = nil, 1.9
        if not yakalaniyor then
            for _, k in ipairs(kurbanlar) do
                if npc_yasiyor(k) and not kurtuldu[k] then
                    local x, y, z = npc_konum(k)
                    local hal = npc_durum(k)
                    local m = math.sqrt((x - px) ^ 2 + (z - pz) ^ 2)
                    if math.abs(y - py) < 1.2 and m < uzak and (hal == "duruyor" or hal == "yuruyor" or hal == "konusuyor" or hal == "saklaniyor") then kisi, uzak = k, m end
                end
            end
        end
        if not kisi then nokta_sil("tasma") bekle(0.1)
        elseif kullanildi("tasma") then
            nokta_sil("tasma")
            npc_dur(kisi, 1)
            if not anlatti then anlatti = true yazi("Disliler tikirdiyor. Kimse duymadan acmaliyim.", 3) end
            local x, y, z, fx, _, fz = npc_bas(kisi)
            local boy = math.sqrt(fx * fx + fz * fz)
            fx, fz = fx / boy, fz / boy
            isik("Tasma isigi", 1)
            tasma_isigi(x + fx * 0.42 + fz * 0.2, y + 0.12, z + fz * 0.42 - fx * 0.2)
            maymuncuk(x + fx * 0.135, y - 0.125, z + fz * 0.135, math.deg(math.atan(fx, fz)), math.min(0.2 + kurtulan * 0.08, 0.6))
            local bip = zaman()
            while maymuncuk_durum() == "ugrasiyor" do
                npc_dur(kisi, 1)
                if zaman() > bip then
                    bip = zaman() + 1.3
                    ses_yer("tasma_tik.wav", x, y - 0.1, z, 0.8)
                    gurultu(x, y, z, 4)
                end
                if yakalaniyor or not npc_yasiyor(kisi) or avci_durum(adam) == "kovaliyor" then maymuncuk_birak() break end
                bekle()
            end
            isik("Tasma isigi", 0)
            if maymuncuk_durum() == "acildi" and npc_yasiyor(kisi) then
                kurtar(kisi)
                npc_dur(kisi, 3)
                yazi(TESEKKUR[(kurtulan - 1) % #TESEKKUR + 1], 3.5)
                if kurtulan == 1 then paralel(function() bekle(4) ev_sahibi({ "Birini biraktin. Bunu deneyen ilk sen degilsin.", "Ondan onceki simdi benim kolem." }) end) end
            end
        else
            npc_dur(kisi, 0.4)
            local x, y, z, fx, _, fz = npc_bas(kisi)
            nokta("tasma", "Tasmayi ac", x + fx * 0.1, y - 0.14, z + fz * 0.1, 2.2)
            bekle(0.06)
        end
    end
    nokta_sil("tasma")
end

-- Olenin tasmasi acilir, icinden fisek duser
function olenleri_izle()
    local bakildi, ilk = {}, true
    while npc_yasiyor(adam) and not gidiyor do
        for _, k in ipairs(kurbanlar) do
            if not bakildi[k] and k ~= bagli and not npc_yasiyor(k) then
                bakildi[k] = true
                if not kurtuldu[k] then
                    tasma_cikar(k)
                    if npc_kim_oldurdu(k) ~= adam then
                        local x, y, z = npc_konum(k)
                        bekle(0.8)
                        if x then
                            x, y, z = npc_konum(k)
                            esya("SHOTGUN_SHELLS", x, kat_zemini(y) + 0.01, z, 30, 0.06, FISEK_ODUL)
                            if ilk and not yakalaniyor then ilk = false yazi("Tasmasi acildi. Icinden fisek dustu... Odul bu.", 4) end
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
    oyuncu_koy(36.3, 34.025, 28.7, 15, 12)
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

function masayi_kur()
    nesne("masa", "KUMAR_MASA", KUMAR[1], KUMAR[2], KUMAR[3])
    engel(KUMAR[1], KUMAR[2] + KUMAR[4] / 2, KUMAR[3], 1.06, KUMAR[4], 1.54, 0, "masa")
    for kim, d in pairs(DUZENEK) do
        nesne("duzenek " .. kim, "DUZENEK", d[1], KUMAR[2] + KUMAR[4], d[2], d[3])
        nesne("cark " .. kim, "DUZENEK_CARK", 0.056 * d[4], 0.18, 0, 0, 1, "duzenek " .. kim)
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
        if t >= 1 then break end
        bekle()
    end
    lamba(kim, kac, true)
    ses_yer("SPAS_RackIn.wav", d[1], KUMAR[2] + 1, d[2], 1, 0.85)
end

function atesle(kim)
    silah_at(namlu(kim))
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

function kart_oyunu()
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

    local function ver(el, benim, acik)      -- Desteden bir kart kayar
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
            while kart_degeri(onun) < O_DURUR or (kart_degeri(onun) < b and kart_degeri(onun) < 17) do ver(onun, false, true) durum() bekle(0.7) end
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

function acilis_oyunu()
    local mx, my, mz = KUMAR[1], KUMAR[2] + KUMAR[4], KUMAR[3]
    bicagi_koy()                                     -- Hep eski odasinda
    ev_sahibi({ "Uyandin. Guzel.", "Citayi yukseltmek istiyordun. Bu evi sen secmedin. Ev seni secti.",
        "Oyun yirmi bir. Kaybettigin her el, carki bir dis ilerletir.",
        "Uc dis, bir tetik. Namlularin biri sana bakiyor, biri ona.",
        "Kazanan kapidan cikar." }, true, true)
    while not kart_oyunu() do
        atesle("ben")
        karart(1, 0.04)
        kalp_durdur(0.1)
        bekle(1.6)
        bitis("KAYBETTIN", "Ev Sahibi baska bir oyuncu bulur.", "", "R  -  yeniden otur")
        while not basildi("R") do bekle() end
        bitis()
        for i = 1, 3 do lamba("ben", i, false) lamba("o", i, false) end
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
        ses("anahtar.wav", 0.8, 0.7)
        npc_ses(bagli, "ciglik", 1)
        bekle(0.55)
        atesle("o")
        salla(0.14, 0.7)
        npc_diz(bagli, false)
        tasma_cikar(bagli)
        npc_kopar(bagli, "bas")
        npc_oldur(bagli, 2.6, 1.3)
        nesne_sil("zincir")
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
            kamera_bagla("koltuk", 0.10 * s, 1.68 - 0.06 * s, -0.10 * s, 34 * s, 55 - 45 * s, 26 - 18 * s, -31 + 3 * s)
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
        for i = 1, 3 do lamba("o", i, false) end
        titreme(1)
        kurtar(bagli)
        npc_diz(bagli, false)
        nesne_sil("zincir")
        karart(0, 1.5)
        bekle(0.8)
        anahtar_indir(mx + 0.02, my + 0.12, mz)
    end
    for i = 1, 3 do lamba("ben", i, false) end
    ses("tasma_acil.wav", 0.8, 0.9)
    kamera_birak()
    oyuncu_koy(36.5, UST, mz, 270, -18)
    kontrol(true)
    if secim == "sik" then
        yazi("Anahtar onun onunde asili.", 3.5)
        gorev("Anahtari al, odadan cik")
        paralel(function() bekle(3.8) ev_sahibi({ "Dusunmedin bile. Seni sevdim.", "Evdekilerin boynunda birer tasma var. Her olu, koleme bir hediye. Unutma." }) end)
    else
        yazi("Elim... Bir daha duzgun nisan alamam.", 3)
        gorev("Anahtari al, odadan cik")
        paralel(function()
            bekle(3.4)
            yazi("- Neden... neden yaptin bunu?", 2.5)
            bekle(2.9)
            yazi("- Pompali depoda. Evdekilerin tasmasini maymuncukla acabilirsin. Olu istemiyor musun, ac.", 5)
            bekle(5.4)
            ev_sahibi({ "Ilginc. Elini benim icin harcadin.", "Ondan onceki de birini birakmisti. Simdi benim kolem." })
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
        if i < #KURBANLAR then npc_gezi(kurbanlar[i], gezi_yerleri(k[2], k[3], k[4]), true) end
    end
    bagli = kurbanlar[#KURBANLAR]
    npc_diz(bagli)
    npc_masa(bagli, KUMAR[1] + 0.33, KUMAR[2] + KUMAR[4], KUMAR[3])
    for _, ad in ipairs({ "Rockingchair 4", "vintage crutches 2", "small wooden table 4", "Television 2", "concrete cat statue 1", "painted wooden stool 4" }) do harita_sil(ad) end
    masayi_kur()
    nesne("tv masasi", "PH_small_wooden_table_01", TVLER[1][2], UST, TVLER[1][4], TVLER[1][5])
    nesne("televizyon", "PH_Television_01", TVLER[1][2], TVLER[1][3], TVLER[1][4], TVLER[1][5])
    nesne("sandalye", "PH_dining_chair_02", 36.62, UST, KUMAR[3] + 0.75, 200)
    nesne("zincir", "ZINCIR", 38.42, UST, KUMAR[3], 270)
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
        kamera_bagla("koltuk", 0, 1.50 + 0.18 * s, 0.1 * (1 - s), 0, 0, 0, -78 + 47 * s)
        bekle()
    end
    kamera_bagla("koltuk", 0, 1.68, 0, 0, 55, 26, -31)     -- Bundan sonra fareyle bakar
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
        yazi("Tartinin kablosu ana kapinin kilidine gidiyor. 150 kilo.", 4.5)
        bekle(5)
        yazi("Cesetleri tepsiye tasi: E ye basili tut. Agir gelirse bicakla parcala.", 5.5)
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
            else yazi(baygin_suresi() < 15 and "Dustu! Ama birazdan kalkar. KAC!" or "Yine dustu. Bu sefer daha cabuk kalkacak.", 3) end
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
        if npc_baygin(adam) and y > CATI - 0.7 and math.sqrt((x - MAKINE[1]) ^ 2 + (z - MAKINE[3]) ^ 2) < 4.2 then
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

function oyunun_sonunu_bekle()
    while kalan_kurban() > 0 or yakalaniyor do
        if not npc_yasiyor(adam) or gidiyor then return end
        bekle(0.3)
    end
    bekle(3)
    ev_sahibi(benim_avim() > kurtulan and { "Kimse kalmadi. Citayi gercekten yukselttin.", "Son oyun: kolem ve sen. Makineye elektrik verdim.", "Biriniz iceri girecek." }
        or { "Kimse kalmadi. Cogunu biraktin.", "O da bir zamanlar biraktigini sanmisti.", "Son oyun: kolem ve sen. Makineye elektrik verdim. Biriniz iceri girecek." })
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
                if not yakalaniyor and not tv_mesgul then yazi(onun_avi == 1 and "Birini o oldurdu... Avimi caliyor. Her ceset onu guclendiriyor." or "Birini daha aldi, " .. kat_adi(y) .. ".", 4) end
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
                if npc_yasiyor(k) and not kurtuldu[k] and k ~= bagli and x and zaman() > (vazgecti[k] or 0) and (cati_acik or y < CATI - 0.7) then
                    aday[#aday + 1] = k
                    if math.abs(y - ay) < 1.5 then aday[#aday + 1] = k aday[#aday + 1] = k end   -- Once kendi katindakiler
                end
            end
            if #aday > 0 then
                hedef = aday[math.random(#aday)]
                avci_avla(adam, hedef)
            end
            sira = zaman() + a.avlar * (0.8 + math.random() * 0.4)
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
    paralel(tasmalari_izle)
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
        local ben = benim_avim()
        local metin
        if baygin and son_oyun then metin = (cati_acik and "O baygin: catidaki ogutucuye surukle" or "O baygin: once cati kilidini ac") .. (baygin < 9 and "  -  uyanmak uzere!" or "")
        elseif sayi == 0 then metin = "Son oyun: onu catiya cek, bayilt, ogutucuye at"
        elseif baygin and not kandirdi and cati_acik then metin = "O baygin: catidaki ogutucuye surukle"
        else metin = "Evde " .. sayi .. " kisi kaldi: oldur ya da tasmasini ac" end
        if ben + onun_avi + kurtulan > 0 then metin = metin .. "  -  sen " .. ben .. (onun_avi > 0 and ", o " .. onun_avi or "") .. (kurtulan > 0 and ", kurtulan " .. kurtulan or "") end
        if not (baygin and son_oyun) then
            if sayi > 0 and sayi <= 2 then metin = metin .. "  -  biri " .. kat_adi(y) end
            if not silah_var("Remington870") then metin = metin .. "  -  pompaliyi bul" end
            local kg = ogutucu_durum("ogutucu")
            if not cati_acik then metin = metin .. "  -  cati kilidi: " .. sekil_takili .. "/3 sekil"
            elseif kg > 0 or oda_goruldu then metin = metin .. string.format("  -  ya da catidaki tarti: %d/%d kg", math.floor(kg), HEDEF_KG) end
        end
        if not yakalaniyor then gorev(metin) end
        if sayi ~= son_sayi then
            if son_sayi > 0 and sayi == 1 then yazi("Bir kisi kaldi.", 3) end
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
local ISABET, HASAR = 0.40, 5      -- Polisin nisani (0 - 1) ve bir merminin goturdugu can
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
    local basi, ikinci = zaman(), false
    while true do
        local kalan = kalan_polis()
        if not ikinci and (kalan <= 5 or zaman() - basi > 45) then   -- Arkadan ikisi daha
            ikinci = true
            for _, p in ipairs({ { 42.6, 31.05, 35.4 }, { 43.2, 31.05, 36.5 } }) do polis_gelir(p[1], p[2], p[3], 90, false) end
            ihbar()
            yazi("- Ates ediyor! Destek, iceri!", 2.5)
        elseif kalan == 0 then break end
        -- Uc kisi hemen girer, arabadakiler onlar dustukce ya da 9 saniyede bir
        polisleri_yonlendir(3 + math.floor((zaman() - basi) / 9))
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
