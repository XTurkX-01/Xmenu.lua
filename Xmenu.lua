--[[ X Menü  |  by Rip  |  LocalScript   (1/3) ]]

local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local UIS = game:GetService("UserInputService")
local TweenService = game:GetService("TweenService")
local Stats = game:GetService("Stats")
local HttpService = game:GetService("HttpService")
local Lighting = game:GetService("Lighting")
local lp = Players.LocalPlayer
local cam = workspace.CurrentCamera
local startT = os.clock()
local rnd = Random.new()

-- ===== Durum =====
local S = {
	fly = false, noclip = false, spin = false, fire = false, neon = false, glow = false,
	rgb = false, rainbow = false, colorAnim = false, aura = false, radar = false, orbit = false,
	antifall = false, proxAlarm = false, shield = false, timeOn = false, lightning = false, wsOn = false, jpOn = false,
	autoAB = false, autoCD = false, followOn = false,
	speed = 80, spinPower = 1000, rgbSpeed = 3, glowB = 4, range = 300, orbitR = 60, orbitS = 8, dwell10 = 6,
	followDist = 25, proxDist = 40, wxInt = 5, clock10 = 120, ws = 16, jp = 50,
	flingPower = 900, flingDur = 12, flingOffset = 2, flingMode = "vehicle", flingOn = false,
	multiLoop = false, multiDur = 30, esp = false, espRange = 800, espAge = true, espDisplay = true,
	bodyH = 100, bodyW = 100, bodyD = 100, bodyHead = 100,
	auraType = "neon", weather = "clear", filter = "off",
	driveAssist = true, proxEscape = false, radioLoop = true, radioVol = 50, autoSave = true,
	alphaP = 0, scaleP = 100, lang = "tr", menuRGB = false, bgRGB = false, adaptive = true, device = "auto", corner = "bl",
	accR = 0, accG = 200, accB = 110, bgR = 242, bgG = 243, bgB = 245, style = "flat", openAnim = "pop",
	mute = false, volOpen = 60, volClick = 60, volErr = 60, volNote = 60,
	shape = "soft", radiusP = 100, strokeT = 1, fontIdx = 1, boldAll = false, typeDelta = 0, lineH10 = 10,
}
local SAVE_KEYS = {"speed", "spinPower", "rgbSpeed", "glowB", "range", "orbitR", "orbitS", "dwell10", "followDist", "proxDist",
	"wxInt", "ws", "jp", "auraType", "driveAssist", "proxEscape", "radioLoop", "radioVol", "autoSave", "alphaP", "scaleP", "lang",
	"menuRGB", "bgRGB", "adaptive", "device", "corner", "accR", "accG", "accB", "bgR", "bgG", "bgB", "style", "openAnim", "mute",
	"volOpen", "volClick", "volErr", "volNote", "shape", "radiusP", "strokeT", "fontIdx", "boldAll", "typeDelta", "lineH10",
	"flingPower", "flingDur", "flingOffset", "flingMode", "multiLoop", "multiDur", "esp", "espRange", "espAge", "espDisplay"}
local FEATURES = {"fly", "noclip", "spin", "rgb", "rainbow", "colorAnim", "neon", "glow", "fire", "aura", "radar", "orbit",
	"antifall", "proxAlarm", "shield", "timeOn", "lightning", "wsOn", "jpOn", "followOn", "flingOn", "multiLoop", "esp"}
local dirs = {f = false, b = false, l = false, r = false, u = false, d = false}
local colA, colB = Color3.fromRGB(255, 0, 120), Color3.fromRGB(0, 200, 255)
local points = {}
local routes = {autoAB = {1, 2}, autoCD = {3, 4}}
local job, vehicle, mainPart, hold, seated, safeCF, followTarget, specTarget
local flingTarget, burstUntil = nil, 0
local multiSel, multiQueue, multiIdx, multiUntil = {}, {}, 1, 0
local frameTarget, espObjs = nil, {}
local orb = {on = false}
local parts, initParts, fires, seatCache = {}, 0, {}, {}
local originals = {}
local origColor = setmetatable({}, {__mode = "k"})
local origMat = setmetatable({}, {__mode = "k"})
local glowPart, glowLight
local fps, fpsHist, memHist, conns = 60, {}, {}, {}
local binds, refreshers, panels, scalables = {}, {}, {}, {}
local texts, corners, strokes = {}, {}, {}
local themeReg, accReg = {}, {}
local chatHooked, introDone = false, false
local curSec = 1

-- ===== Kayıt (oyuncu ID'sine göre) =====
local FILE = "XMenu_" .. lp.UserId .. ".json"
local canFile = (writefile ~= nil and readfile ~= nil and isfile ~= nil)
local DATA = {notes = {}, favs = {}, profiles = {}}
local lastSaved = ""
function loadData()
	if not canFile then return end
	local ok, raw = pcall(function() if isfile(FILE) then return readfile(FILE) end end)
	if not (ok and raw) then return end
	local ok2, t = pcall(function() return HttpService:JSONDecode(raw) end)
	if not (ok2 and type(t) == "table") then return end
	if type(t.S) == "table" then
		for _, k in ipairs(SAVE_KEYS) do
			if t.S[k] ~= nil and type(t.S[k]) == type(S[k]) then S[k] = t.S[k] end
		end
	end
	for _, k in ipairs({"notes", "favs", "profiles"}) do
		if type(t[k]) == "table" then DATA[k] = t[k] end
	end
end
function snapshot()
	local t = {}
	for _, k in ipairs(SAVE_KEYS) do t[k] = S[k] end
	return t
end
function saveData()
	if not (canFile and S.autoSave) then return end
	local ok, raw = pcall(function()
		return HttpService:JSONEncode({S = snapshot(), notes = DATA.notes, favs = DATA.favs, profiles = DATA.profiles})
	end)
	if ok and raw ~= lastSaved then
		if pcall(writefile, FILE, raw) then lastSaved = raw end
	end
end
loadData()
local accBase = Color3.fromRGB(S.accR, S.accG, S.accB)

-- ===== Dil =====
local D = {}
function d(k, tr, en) D[k] = {tr, en} end
d("hubTitle", '<font color="#FF2B2B">X</font> Menü', '<font color="#FF2B2B">X</font> Menu')
d("fly", "Fly", "Fly"); d("noclip", "Noclip", "Noclip"); d("spin", "Spin", "Spin"); d("fire", "Alev", "Flame")
d("neon", "Neon Görünüm", "Neon Look"); d("glow", "Alt Işık", "Underglow"); d("rgb", "RGB Efekt", "RGB Effect")
d("rainbow", "Rainbow Paint", "Rainbow Paint"); d("colorAnim", "Renk Animasyonu", "Color Animation")
d("aura", "Aura", "Aura"); d("radar", "Radar", "Radar"); d("orbit", "Orbit", "Orbit"); d("antifall", "Anti-Fall", "Anti-Fall")
d("proxAlarm", "Yaklaşma Alarmı", "Proximity Alarm"); d("shield", "Kalkan", "Shield")
d("timeOn", "Zaman Kontrolü", "Time Control")
d("lightning", "Yıldırım", "Lightning"); d("wsOn", "Yürüme Hızı", "Walk Speed"); d("jpOn", "Zıplama", "Jump")
d("followOn", "Takip", "Follow"); d("route", "Rota", "Route")
d("tFling", "Fling", "Fling"); d("flingOn", "Sürekli fling (loop)", "Continuous fling (loop)")
d("flingHint", "Hedef seç, araba hedefe ışınlanır ve her karede yüksek hız verilir; temas eden savrulur. Hedef yoksa araba olduğu yerde titreşir, dokunan uçar. Rota açıkken rota önceliklidir, fling sadece hız basar.", "Pick a target; the car teleports onto it and gets huge velocity every frame, so anything touching it flies. With no target the car vibrates in place. Routes take priority; fling only adds velocity.")
d("flingHint2", "Araç modu için arabaya bin. Karakter modunda koltuktan çık. Sapma 0 iken tam üst üste ışınlanır.", "Sit in a car for vehicle mode. Get out of the seat for character mode. Offset 0 lands exactly on the target.")
d("flingTarget", "Hedef", "Target"); d("flingNone", "Hedef yok", "No target")
d("flingClear", "Hedefi kaldır", "Clear target"); d("flingMode", "Fling gövdesi", "Fling body")
d("fmVeh", "Araç", "Vehicle"); d("fmChar", "Karakter", "Character")
d("flingPower", "Fling gücü", "Fling power"); d("flingDur", "Tek atış süresi", "Burst duration")
d("flingOffset", "Sapma", "Offset"); d("flingGo", "Tek atış ▶", "One shot ▶")
d("flingState", "Durum", "State"); d("needTarget", "Önce hedef seç", "Pick a target first")
d("miniFling", "Fling Paneli", "Fling Panel")
d("tMulti", "Çoklu Fırlatma", "Multi Fling")
d("multiHint", "Oyuncuları işaretle, butona bas; araba sırayla hepsinin üstüne ışınlanıp her birini savurur. Sürekli döngü açıkken durdurana kadar devam eder.", "Mark players and press the button; the car teleports onto each in turn and launches them. With the loop on it keeps going until you stop it.")
d("multiGo", "Seçilenleri uçur ▶", "Launch selected ▶")
d("multiLoop", "Sürekli döngü", "Continuous loop")
d("multiDur", "Döngü süresi", "Loop duration")
d("multiAll", "Hepsini seç", "Select all")
d("multiState", "Kuyruk", "Queue"); d("needSel", "Önce oyuncu seç", "Select players first")
d("tEsp", "ESP", "ESP")
d("espHint", "Oyuncuların üstünde isim, görünen ad ve hesap yaşı görünür. Sadece sen görürsün.", "Shows name, display name and account age above players. Only you see it.")
d("espRange", "Görüş menzili", "View range"); d("espAge", "Hesap yaşını göster", "Show account age")
d("espDisplay", "Görünen adı göster", "Show display name"); d("espRefresh", "Yenile", "Refresh")
d("speed", "Hız", "Speed"); d("spinPower", "Dönme Gücü", "Spin Power"); d("rgbSpeed", "Renk Hızı", "Color Speed")
d("glowB", "Işık Parlaklığı", "Light Brightness"); d("range", "Menzil", "Range"); d("orbitR", "Yarıçap", "Radius")
d("orbitS", "Orbit Hızı", "Orbit Speed"); d("dwell10", "Durak Süresi", "Stop Time")
d("followDist", "Takip Mesafesi", "Follow Distance"); d("proxDist", "Alarm / Kalkan Mesafesi", "Alarm / Shield Distance")
d("wxInt", "Efekt Şiddeti", "Effect Intensity"); d("clock10", "Saat", "Time"); d("ws", "Hız Değeri", "Speed Value")
d("jp", "Zıplama Gücü", "Jump Power"); d("bodyH", "Boy", "Height"); d("bodyW", "Genişlik", "Width")
d("bodyD", "Derinlik", "Depth"); d("bodyHead", "Kafa", "Head"); d("radioVol", "Müzik Sesi", "Music Volume")
d("alphaP", "Menü Şeffaflığı", "Menu Opacity"); d("scaleP", "Menü Boyutu", "Menu Scale")
d("accR", "Vurgu R", "Accent R"); d("accG", "Vurgu G", "Accent G"); d("accB", "Vurgu B", "Accent B")
d("bgR", "Zemin R", "Background R"); d("bgG", "Zemin G", "Background G"); d("bgB", "Zemin B", "Background B")
d("volOpen", "Açılış Sesi", "Open Sound"); d("volClick", "Tık Sesi", "Click Sound"); d("volErr", "Hata Sesi", "Error Sound")
d("volNote", "Bildirim Sesi", "Notice Sound"); d("radiusP", "Köşe Yuvarlaklığı", "Corner Radius")
d("strokeT", "Çerçeve Kalınlığı", "Border Thickness"); d("typeDelta", "Yazı Boyutu", "Text Size")
d("lineH10", "Satır Aralığı", "Line Spacing")
d("driveAssist", "Sürüş Uyumu (koltukta sürebil)", "Drive Assist (drive while seated)")
d("proxEscape", "Yaklaşınca Başlangıca Kaç", "Escape to Start on Approach")
d("radioLoop", "Tekrarla", "Loop"); d("autoSave", "Otomatik Kaydet", "Auto Save")
d("menuRGB", "Menü RGB (vurgu)", "Menu RGB (accent)"); d("bgRGB", "Arka Plan RGB", "Background RGB")
d("adaptive", "Uyarlanabilir Menü", "Adaptive Menu"); d("mute", "Sesleri Kapat", "Mute Sounds")
d("boldAll", "Kalın Yazı", "Bold Text")
d("secFLN", "FLN", "FLN"); d("secNotes", "Notlar", "Notes"); d("secChat", "Chat", "Chat"); d("secSet", "Ayarlar", "Settings")
d("tMove", "Hareket", "Movement"); d("tRoutes", "Rotalar", "Routes"); d("tPlayers", "Oyuncular", "Players")
d("tLook", "Görünüm", "Appearance"); d("tWorld", "Dünya", "World"); d("tGuard", "Koruma", "Guard")
d("tChar", "Karakter", "Character"); d("tMusic", "Müzik", "Music"); d("tPerf", "Performans", "Performance")
d("tHealth", "Modül Sağlığı", "Module Health"); d("tSearch", "Her Şeyi Ara", "Search Everything")
d("nProfile", "Profil", "Profile"); d("nNotes", "Oyuncu Notları", "Player Notes"); d("nLog", "Etkileşim Kaydı", "Interaction Log")
d("cQuick", "Hızlı Mesajlar", "Quick Messages"); d("cTpl", "Şablon & Favori", "Templates & Favorites")
d("cGen", "Üreticiler", "Generators"); d("sTheme", "Renk & Stil", "Color & Style"); d("sScreen", "Ekran", "Screen")
d("sText", "Dil & Yazı", "Language & Text"); d("sSound", "Ses & Şekil", "Sound & Shape")
d("sProfiles", "Profiller", "Profiles"); d("sAdv", "Gelişmiş", "Advanced")
d("hintDrive", "Fly açıkken koltukta gaz/direksiyon kullanınca araç serbest kalır ve sürebilirsin.", "With fly on, using throttle/steer while seated releases the car so you can drive.")
d("hintFly", "Fly açınca yön paneli çıkar, basılı tutarak uç.", "Fly shows a direction pad, hold it to move.")
d("hintRoutes", "İki noktayı kaydedince araç otomatik gidip gelir.", "The car runs back & forth once both points are saved.")
d("hintFire", "Alev, neon ve aura sadece senin ekranında görünür.", "Flame, neon and aura are only visible to you.")
d("hintWorld", "Gün/gece, hava ve yıldırım sadece senin ekranında görünür.", "Time, weather and lightning are only visible to you.")
d("hintChar", "Bazı oyunlar bu değerleri geri sıfırlar. Vücut ölçüsü sadece sende görünür.", "Some games reset these values. Body scale is only visible to you.")
d("hintMusic", "Bir ses ID'si yaz ve çal. Oyun izin vermezse çalmaz.", "Enter an audio ID and play. It won't play if the game blocks it.")
d("hintGuard", "Yaklaşan oyuncuyu bildirir ve istersen kaçar. Kalkan açıkken aracın itilmesi engellenir. Başkalarını itmez veya fırlatmaz.", "Alerts you about approaching players and can escape. Shield resists your own car being pushed. It never pushes or flings anyone.")
d("backHint", "Menü kaybolursa sohbete /back yaz. PC'de RightShift de çalışır.", "If the menu is lost, type /back in chat. RightShift works on PC.")
d("hintSave", "Ayarlar oyuncu ID'ne göre kaydedilir ve menü açılınca yüklenir.", "Settings are saved per player ID and loaded when the menu opens.")
d("saveOn", "Kayıt: aktif", "Saving: active"); d("saveOff", "Kayıt: bu ortamda dosya yazma yok", "Saving: file writing not available here")
d("save", "Kaydet", "Save"); d("go", "Git", "Go"); d("stop", "Durdur ■", "Stop ■")
d("autoRoute", "Otomatik gidip gel", "Auto back & forth"); d("route12", "Rota 1 ↔ 2", "Route 1 ↔ 2"); d("route34", "Rota 3 ↔ 4", "Route 3 ↔ 4")
d("refresh", "Yenile", "Refresh"); d("toCar", "Araç →", "Car →"); d("toMe", "Ben →", "Me →")
d("watch", "İzle", "Watch"); d("follow", "Takip", "Follow"); d("unfollow", "Takibi bırak", "Stop following")
d("noPlayer", "Oyuncu bulunamadı", "Player not found"); d("centerHere", "Merkezi buraya koy", "Set center here")
d("setStart", "Başlangıcı kaydet", "Save start"); d("goStart", "Başlangıca dön", "Return to start")
d("colorA", "Renk A", "Color A"); d("colorB", "Renk B", "Color B")
d("compact", "Kompakt mod", "Compact mode"); d("closeMenu", "Menüyü kapat (hepsini durdur)", "Close menu (stop all)")
d("destroyAll", "Scripti tamamen kaldır", "Remove script completely")
d("center", "Menüyü ortala", "Center menu"); d("emergency", "ACİL DURDUR", "EMERGENCY STOP")
d("stopped", "Tüm modüller durduruldu", "All modules stopped")
d("miniQuick", "Hızlı Kontrol", "Quick Controls"); d("miniRoutes", "Rota Paneli", "Routes Panel")
d("miniMon", "Araç Monitörü", "Vehicle Monitor"); d("miniPerf", "Performans", "Performance")
d("panels", "Kısayol Panelleri", "Shortcut Panels")
d("play", "Çal ▶", "Play ▶"); d("pstop", "Durdur ■", "Stop ■"); d("reset", "Sıfırla", "Reset")
d("send", "Gönder", "Send"); d("copy", "Kopyala", "Copy"); d("fav", "★", "★"); d("unfav", "✕", "✕")
d("favAdd", "★ Favoriye ekle", "★ Add to favorites"); d("newTopic", "Yeni konu", "New topic"); d("newNick", "Yeni isim", "New nickname")
d("clear", "Temizle", "Clear"); d("noteSave", "Notu kaydet", "Save note"); d("noteDel", "Notu sil", "Delete note")
d("export", "Dışa aktar", "Export"); d("import", "İçe aktar", "Import")
d("slot1", "Profil 1", "Profile 1"); d("slot2", "Profil 2", "Profile 2"); d("slot3", "Profil 3", "Profile 3")
d("load", "Yükle", "Load")
d("accent", "Vurgu Rengi", "Accent Color"); d("bgcol", "Arka Plan Rengi", "Background Color")
d("device", "Cihaz", "Device"); d("devAuto", "Otomatik", "Auto"); d("devPC", "PC", "PC"); d("devPhone", "Telefon", "Phone")
d("restoreCorner", "Geri Getir Tuşu Konumu", "Restore Button Position")
d("cBL", "Sol Alt", "Bottom Left"); d("cBR", "Sağ Alt", "Bottom Right"); d("cTL", "Sol Üst", "Top Left"); d("cTR", "Sağ Üst", "Top Right")
d("colorsT", "Renkler", "Colors"); d("screenT", "Ekran", "Screen"); d("speedT", "Hız Ayarları", "Speed Settings")
d("style", "Menü Stili", "Menu Style"); d("stFlat", "Düz", "Flat"); d("stGlass", "Buzlu Cam", "Glass")
d("stNeon", "Neon", "Neon"); d("stGold", "Altın", "Gold"); d("openAnim", "Açılış Animasyonu", "Open Animation")
d("oaPop", "Büyüyerek", "Pop-up"); d("oaSlide", "Kayarak", "Slide-in")
d("shape", "Menü & Buton Şekli", "Menu & Button Shape"); d("shSquare", "Kare", "Square"); d("shSoft", "Yumuşak", "Soft"); d("shPill", "Hap", "Pill")
d("lang", "Dil", "Language"); d("fontLbl", "Yazı Tipi", "Font")
d("preview", "Aa Bb Cc 123 – Hızlı kahverengi tilki", "Aa Bb Cc 123 – The quick brown fox")
d("fOff", "Filtre yok", "No filter"); d("fDay", "Gün", "Day"); d("fNight", "Gece", "Night"); d("fSunset", "Gün batımı", "Sunset")
d("wClear", "Açık", "Clear"); d("wRain", "Yağmur", "Rain"); d("wStorm", "Fırtına", "Storm"); d("wFog", "Sis", "Fog"); d("wSnow", "Kar", "Snow")
d("aNeon", "Neon", "Neon"); d("aSpark", "Kıvılcım", "Sparks"); d("aFire", "Ateş", "Fire"); d("aIce", "Buz", "Ice"); d("aRainbow", "Gökkuşağı", "Rainbow")
d("pMorning", "Sabah", "Morning"); d("pNoon", "Öğle", "Noon"); d("pEve", "Akşam", "Evening"); d("pNight", "Gece", "Night")
d("filterL", "Gün/Gece Filtresi", "Day/Night Filter"); d("weatherL", "Hava Durumu", "Weather"); d("auraL", "Aura Türü", "Aura Type")
d("searchPlayer", "Oyuncu ara...", "Search player...")
d("pFps", "FPS", "FPS"); d("pMin", "En düşük", "Min"); d("pAvg", "Ortalama", "Avg"); d("pMax", "En yüksek", "Max")
d("pPing", "Ping", "Ping"); d("pState", "Durum", "Status"); d("good", "İyi", "Good"); d("mid", "Orta", "Medium"); d("bad", "Kötü", "Poor")
d("sPlayers", "Oyuncu sayısı", "Players"); d("sUptime", "Sunucu süresi", "Server uptime")
d("mLua", "Lua belleği", "Lua memory"); d("mTotal", "Toplam bellek", "Total memory"); d("mUI", "Arayüz nesnesi", "UI instances")
d("mReg", "Kayıtlı öğe", "Registered items")
d("mSpeed", "Hız", "Speed"); d("mHeight", "Yükseklik", "Height"); d("mParts", "Parça", "Parts")
d("mMass", "Kütle", "Mass"); d("mTilt", "Eğim", "Tilt"); d("mGround", "Zemin", "Ground")
d("ground", "Yerde", "On ground"); d("air", "Havada", "Airborne")
d("hVeh", "Araç algılama", "Vehicle detection"); d("hChat", "/back komutu", "/back command"); d("hSnd", "Sesler", "Sounds")
d("searchPh", "Özellik ara...", "Search features..."); d("noRes", "Sonuç yok", "No results")
d("active", "Aktif", "Active"); d("none", "Hiçbiri", "None")
d("noVeh", "Araç yok – bir arabaya bin", "No vehicle – get in a car")
d("savedN", "Nokta kaydedildi", "Point saved"); d("needBind", "Önce bir arabaya bin", "Get in a car first")
d("needPoint", "Önce noktaları kaydet", "Save the points first"); d("startSaved", "Başlangıç kaydedildi", "Start saved")
d("centerSet", "Merkez ayarlandı", "Center set"); d("antiMsg", "Anti-Fall: güvenli konuma alındı", "Anti-Fall: moved to a safe spot")
d("proxMsg", "Yaklaşan oyuncu", "Player approaching"); d("up", "Yukarı", "Up"); d("down", "Aşağı", "Down")
d("padTitle", "Fly  •  basılı tut", "Fly  •  hold")
d("pfName", "Kullanıcı adı", "Username"); d("pfDisplay", "Görünen ad", "Display name"); d("pfAge", "Hesap yaşı (gün)", "Account age (days)")
d("pfPremium", "Premium", "Premium"); d("yes", "Var", "Yes"); d("no", "Yok", "No"); d("pfSession", "Oturum süresi", "Session time")
d("socTitle", "Sosyal Sayaç (aynı sunucuda geçen süre)", "Social Timer (time on the same server)")
d("noteHint", "Bir oyuncu seç, notunu yaz ve kaydet.", "Pick a player, write a note and save.")
d("noteSel", "Seçili", "Selected"); d("notesTitle", "Kayıtlı notlar", "Saved notes"); d("recentTitle", "Son görülenler", "Recently seen")
d("ago", "önce", "ago"); d("logEmpty", "Henüz kayıt yok", "No entries yet"); d("noteSaved", "Not kaydedildi", "Note saved")
d("copied", "Kopyalandı", "Copied"); d("copyManual", "Kopya kutusundan elle kopyala", "Copy manually from the box")
d("copyBox", "Kopya kutusu", "Copy box"); d("tplPh", "Mesajını yaz... ({me} ve {time} kullanılabilir)", "Type your message... ({me} and {time} work)")
d("favTitle", "Favori mesajlar", "Favorite messages"); d("topicL", "Sohbet konusu", "Chat topic"); d("nickL", "Takma ad", "Nickname")
d("qm1", "Merhaba!", "Hello!"); d("qm2", "Nasılsın?", "How are you?"); d("qm3", "Teşekkürler!", "Thanks!")
d("qm4", "Görüşürüz!", "See you!"); d("qm5", "GG!", "GG!"); d("qm6", "Güzel araba!", "Nice car!")
d("qm7", "Yardım lazım mı?", "Need any help?"); d("qm8", "Bir tur atalım mı?", "Want to go for a ride?")
d("tp1", "En sevdiğin oyun hangisi?", "What's your favorite game?"); d("tp2", "Bugün ne yaptın?", "What did you do today?")
d("tp3", "Hangi arabayı daha çok seviyorsun?", "Which car do you like most?"); d("tp4", "Dünyada nereyi görmek isterdin?", "Where in the world would you like to go?")
d("tp5", "En sevdiğin müzik türü ne?", "What's your favorite music genre?"); d("tp6", "Süper güç seçsen hangisi olurdu?", "Which superpower would you pick?")
d("tp7", "Hayvan olsan ne olurdun?", "Which animal would you be?"); d("tp8", "Bu oyuna nasıl başladın?", "How did you start this game?")

function T(k)
	local v = D[k]
	if not v then return k end
	return v[S.lang == "tr" and 1 or 2]
end
function bind(o, k, pre, post)
	binds[#binds + 1] = {o, k, pre or "", post or ""}
	o.Text = (pre or "") .. T(k) .. (post or "")
end
function relang()
	for _, b in ipairs(binds) do
		if b[1].Parent then b[1].Text = b[3] .. T(b[2]) .. b[4] end
	end
	for _, f in ipairs(refreshers) do f() end
end
function on(sig, fn)
	local c = sig:Connect(fn)
	conns[#conns + 1] = c
	return c
end

-- ===== Genel yardımcılar =====
function clock()
	local ok, s = pcall(function() return DateTime.now():FormatLocalTime("HH:mm:ss", "en-us") end)
	return ok and s or os.date("%H:%M:%S")
end
local logs = {}
function log(t)
	table.insert(logs, 1, clock() .. "  " .. t)
	if #logs > 40 then table.remove(logs) end
end
function notify(t, err)
	if toast then toast(t, err) end
	if sfx then sfx(err and "err" or "note") end
end
function fmtT(sec)
	sec = math.floor(sec)
	if sec >= 3600 then return string.format("%d:%02d:%02d", sec // 3600, (sec % 3600) // 60, sec % 60) end
	return string.format("%02d:%02d", sec // 60, sec % 60)
end
function myHRP() return lp.Character and lp.Character:FindFirstChild("HumanoidRootPart") end
function hum() local ch = lp.Character return ch and ch:FindFirstChildOfClass("Humanoid") end

-- ===== Aura =====
local AURA = {
	neon = Color3.fromRGB(0, 255, 255), spark = Color3.fromRGB(255, 230, 120), fire = Color3.fromRGB(255, 110, 0),
	ice = Color3.fromRGB(150, 220, 255), rainbow = Color3.fromRGB(255, 0, 200),
}
local auraObjs, auraHL = {}, nil
function clearAura()
	for _, o in ipairs(auraObjs) do o:Destroy() end
	auraObjs, auraHL = {}, nil
end
function applyAura()
	clearAura()
	if not S.aura then return end
	local target = vehicle or lp.Character
	local root = (vehicle and mainPart) or myHRP()
	if not (target and root) then return end
	local col = AURA[S.auraType] or AURA.neon
	local hl = Instance.new("Highlight")
	hl.Adornee = target; hl.FillColor = col; hl.OutlineColor = col
	hl.FillTransparency = 0.7; hl.OutlineTransparency = 0
	hl.Parent = target
	auraObjs[#auraObjs + 1] = hl
	auraHL = hl
	if S.auraType ~= "neon" then
		local e = Instance.new("ParticleEmitter")
		e.Rate = 60; e.Lifetime = NumberRange.new(0.6, 1.2); e.Speed = NumberRange.new(2, 6)
		e.SpreadAngle = Vector2.new(180, 180); e.LightEmission = 0.8
		e.Size = NumberSequence.new({NumberSequenceKeypoint.new(0, 1), NumberSequenceKeypoint.new(1, 0)})
		e.Transparency = NumberSequence.new({NumberSequenceKeypoint.new(0, 0.2), NumberSequenceKeypoint.new(1, 1)})
		if S.auraType == "rainbow" then
			e.Color = ColorSequence.new({
				ColorSequenceKeypoint.new(0, Color3.fromRGB(255, 0, 0)), ColorSequenceKeypoint.new(0.33, Color3.fromRGB(255, 255, 0)),
				ColorSequenceKeypoint.new(0.66, Color3.fromRGB(0, 255, 255)), ColorSequenceKeypoint.new(1, Color3.fromRGB(255, 0, 255)),
			})
		else
			e.Color = ColorSequence.new(col)
		end
		e.Parent = root
		auraObjs[#auraObjs + 1] = e
	end
end

-- ===== Karakter =====
local origChar = {}
function applyChar()
	local h = hum()
	if not h then return end
	if origChar.char ~= lp.Character then origChar = {char = lp.Character} end
	if S.wsOn then
		if not origChar.ws then origChar.ws = h.WalkSpeed end
		h.WalkSpeed = S.ws
	elseif origChar.ws then
		h.WalkSpeed = origChar.ws; origChar.ws = nil
	end
	if S.jpOn then
		if not origChar.jp then origChar.jp = h.JumpPower; origChar.uj = h.UseJumpPower end
		h.UseJumpPower = true; h.JumpPower = S.jp
	elseif origChar.jp then
		h.JumpPower = origChar.jp; h.UseJumpPower = origChar.uj; origChar.jp = nil
	end
end
function applyBody()
	local h = hum()
	if not h then return end
	for name, key in pairs({BodyHeightScale = "bodyH", BodyWidthScale = "bodyW", BodyDepthScale = "bodyD", HeadScale = "bodyHead"}) do
		local v = h:FindFirstChild(name)
		if v and v:IsA("NumberValue") then v.Value = S[key] / 100 end
	end
end
function setSpectate(pl)
	local mine = hum()
	if (not pl) or specTarget == pl then
		specTarget = nil
		if mine then cam.CameraSubject = mine end
		return
	end
	local h = pl.Character and pl.Character:FindFirstChildOfClass("Humanoid")
	if h then specTarget = pl; cam.CameraSubject = h; log("watch " .. pl.Name) end
end

-- ===== Dünya (zaman / hava / yıldırım) =====
local origL = {ClockTime = Lighting.ClockTime, FogEnd = Lighting.FogEnd, FogStart = Lighting.FogStart, FogColor = Lighting.FogColor}
local cc = Instance.new("ColorCorrectionEffect"); cc.Name = "XCC"; cc.Enabled = false; cc.Parent = Lighting
local flashFx = Instance.new("ColorCorrectionEffect"); flashFx.Name = "XFlash"; flashFx.Parent = Lighting
local wxPart = Instance.new("Part")
wxPart.Name = "XWx"; wxPart.Anchored = true; wxPart.CanCollide = false; wxPart.CanQuery = false; wxPart.CanTouch = false
wxPart.Transparency = 1; wxPart.Size = Vector3.new(80, 1, 80); wxPart.Parent = cam
function mkEm(isRain)
	local e = Instance.new("ParticleEmitter")
	e.Enabled = false; e.EmissionDirection = Enum.NormalId.Bottom
	if isRain then
		e.Lifetime = NumberRange.new(1, 1.4); e.Speed = NumberRange.new(90, 110); e.Size = NumberSequence.new(0.2)
		e.Color = ColorSequence.new(Color3.fromRGB(170, 200, 255)); e.Transparency = NumberSequence.new(0.35)
		e.Orientation = Enum.ParticleOrientation.VelocityParallel; e.LightEmission = 0.3; e.SpreadAngle = Vector2.new(5, 5)
	else
		e.Lifetime = NumberRange.new(5, 7); e.Speed = NumberRange.new(8, 14); e.Size = NumberSequence.new(0.35)
		e.Color = ColorSequence.new(Color3.new(1, 1, 1)); e.Transparency = NumberSequence.new(0.15)
		e.SpreadAngle = Vector2.new(25, 25); e.RotSpeed = NumberRange.new(-40, 40); e.LightEmission = 0.6
	end
	e.Parent = wxPart
	return e
end
local rainEm, snowEm = mkEm(true), mkEm(false)
local timeTaken, nextBolt = false, 0
function applyWorld()
	if S.timeOn then
		if not timeTaken then timeTaken = true; origL.ClockTime = Lighting.ClockTime end
		Lighting.ClockTime = S.clock10 / 10
	elseif timeTaken then
		timeTaken = false
		Lighting.ClockTime = origL.ClockTime
	end
	local f = S.filter
	cc.Enabled = (f ~= "off")
	if f == "day" then cc.TintColor = Color3.fromRGB(255, 245, 220); cc.Brightness = 0.03; cc.Saturation = 0.15; cc.Contrast = 0.05
	elseif f == "night" then cc.TintColor = Color3.fromRGB(120, 150, 255); cc.Brightness = -0.18; cc.Saturation = -0.2; cc.Contrast = 0.1
	elseif f == "sunset" then cc.TintColor = Color3.fromRGB(255, 170, 120); cc.Brightness = 0; cc.Saturation = 0.25; cc.Contrast = 0.1 end
	local w, k = S.weather, S.wxInt / 5
	rainEm.Enabled = (w == "rain" or w == "storm")
	snowEm.Enabled = (w == "snow")
	rainEm.Rate = 400 * k; snowEm.Rate = 150 * k
	if w == "fog" then Lighting.FogStart = 0; Lighting.FogEnd = 150; Lighting.FogColor = Color3.fromRGB(200, 200, 205)
	elseif w == "rain" or w == "storm" then Lighting.FogStart = 0; Lighting.FogEnd = 700; Lighting.FogColor = Color3.fromRGB(110, 120, 135)
	elseif w == "snow" then Lighting.FogStart = 0; Lighting.FogEnd = 600; Lighting.FogColor = Color3.fromRGB(225, 230, 240)
	else Lighting.FogStart = origL.FogStart; Lighting.FogEnd = origL.FogEnd; Lighting.FogColor = origL.FogColor end
end
function bolt()
	task.spawn(function()
		for _ = 1, rnd:NextInteger(1, 3) do
			flashFx.Brightness = 0.8
			TweenService:Create(flashFx, TweenInfo.new(0.3), {Brightness = 0}):Play()
			task.wait(rnd:NextNumber(0.1, 0.35))
		end
		task.wait(rnd:NextNumber(0.2, 0.8))
		if sfx then sfx("thunder") end
	end)
end

-- ===== Chat yardımcıları =====
local copyBox
function sendChat(text)
	text = text:gsub("{me}", function() return lp.DisplayName end):gsub("{time}", function() return clock() end)
	local ok = pcall(function()
		local tcs = game:GetService("TextChatService")
		local ch = tcs:FindFirstChild("TextChannels") and tcs.TextChannels:FindFirstChild("RBXGeneral")
		if not ch then error("legacy") end
		ch:SendAsync(text)
	end)
	if not ok then
		pcall(function()
			game:GetService("ReplicatedStorage").DefaultChatSystemChatEvents.SayMessageRequest:FireServer(text, "All")
		end)
	end
	log("chat: " .. text)
end
function copyText(t)
	local ok = false
	if setclipboard then ok = pcall(setclipboard, t) end
	if not ok and toclipboard then ok = pcall(toclipboard, t) end
	if copyBox then copyBox.Text = t end
	notify(ok and T("copied") or T("copyManual"))
end

-- ===== Araç yardımcıları =====
function refreshParts()
	parts, mainPart = {}, nil
	if not vehicle then return end
	local best = 0
	for _, dsc in ipairs(vehicle:GetDescendants()) do
		if dsc:IsA("BasePart") then
			parts[#parts + 1] = dsc
			local v = dsc.Size.X * dsc.Size.Y * dsc.Size.Z
			if v > best and dsc.Transparency < 0.95 then best = v; mainPart = dsc end
		end
	end
	mainPart = vehicle.PrimaryPart or mainPart
end
function restoreCollide()
	for p in pairs(originals) do if p.Parent then p.CanCollide = true end end
	originals = {}
end
function restorePaint()
	for p, c in pairs(origColor) do if p.Parent then p.Color = c end end
	table.clear(origColor)
end
function restoreNeon()
	for p, m in pairs(origMat) do if p.Parent then p.Material = m end end
	table.clear(origMat)
end
function setFire(on_)
	for _, f in ipairs(fires) do f:Destroy() end
	fires = {}
	if not (on_ and vehicle) then return end
	local list = {}
	for _, p in ipairs(parts) do
		if p.Size.Magnitude > 3 then list[#list + 1] = p end
	end
	table.sort(list, function(a, b) return a.Size.Magnitude > b.Size.Magnitude end)
	for i = 1, math.min(6, #list) do
		local f = Instance.new("Fire")
		f.Size = 10; f.Heat = 12
		f.Color = Color3.fromRGB(255, 140, 0); f.SecondaryColor = Color3.fromRGB(255, 60, 0)
		f.Parent = list[i]
		fires[#fires + 1] = f
	end
end
function killGlow()
	if glowPart then glowPart:Destroy() end
	glowPart, glowLight = nil, nil
end
function setVehicle(m)
	restoreCollide(); restorePaint(); restoreNeon(); setFire(false); killGlow(); clearAura()
	vehicle, hold, job, safeCF = m, nil, nil, nil
	orb.on = false
	refreshParts()
	initParts = #parts
	if m then
		points[0] = m:GetPivot().Position
		if S.fire then setFire(true) end
		if S.aura then applyAura() end
		autoCheck()
	end
end
function rootModel(seat)
	local m = seat:FindFirstAncestorOfClass("Model")
	while m and m.Parent and m.Parent:IsA("Model") do m = m.Parent end
	return m
end
function detect()
	local h = hum()
	local seat = h and h.SeatPart
	if seat and (seat:IsA("VehicleSeat") or seat:IsA("Seat")) then
		seated = true
		local m = rootModel(seat)
		if m and m ~= vehicle then setVehicle(m) end
	else
		seated = false
	end
	if vehicle and not vehicle:IsDescendantOf(workspace) then setVehicle(nil) end
end
function driving()
	local h = hum()
	if not h then return false end
	local seat = h.SeatPart
	if seat and seat:IsA("VehicleSeat") and (seat.Throttle ~= 0 or seat.Steer ~= 0) then return true end
	return h.MoveDirection.Magnitude > 0.05
end
local rp = RaycastParams.new()
rp.FilterType = Enum.RaycastFilterType.Exclude
function groundWithin(dist)
	if not mainPart then return false end
	rp.FilterDescendantsInstances = {vehicle, lp.Character}
	return workspace:Raycast(mainPart.Position, Vector3.new(0, -dist, 0), rp) ~= nil
end
function grounded() return groundWithin(8) end
function resetTo(cf)
	vehicle:PivotTo(cf)
	for _, p in ipairs(parts) do
		p.AssemblyLinearVelocity = Vector3.zero
		p.AssemblyAngularVelocity = Vector3.zero
	end
	hold = nil
end
function go(list, loop, route)
	if not vehicle then notify(T("needBind"), true) return end
	for _, i in ipairs(list) do
		if not points[i] then notify(T("needPoint"), true) return end
	end
	job = {list = list, i = 1, loop = loop, wait = 0, route = route}
end
function autoCheck()
	if not vehicle then return end
	for key, r in pairs(routes) do
		if S[key] and points[r[1]] and points[r[2]] and not (job and job.route == key) then
			go(r, true, key)
			return
		end
	end
end
function savePoint(i)
	local h = myHRP()
	if not h then return end
	points[i] = h.Position + Vector3.new(0, 4, 0)
	notify(T("savedN") .. " " .. i)
	autoCheck()
end
function plPos(pl)
	local h = pl.Character and pl.Character:FindFirstChild("HumanoidRootPart")
	return h and (h.Position + Vector3.new(0, 6, 0))
end
function tpVeh(pl)
	local p = plPos(pl)
	if not p then notify(T("noPlayer"), true) return end
	if not vehicle then notify(T("needBind"), true) return end
	resetTo(CFrame.new(p) * vehicle:GetPivot().Rotation)
	log("tp car -> " .. pl.Name)
end
function tpMe(pl)
	local p, me = plPos(pl), myHRP()
	if not p then notify(T("noPlayer"), true) return end
	if me then me.CFrame = CFrame.new(p); log("tp me -> " .. pl.Name) end
end
function followPl(pl)
	if S.followOn and followTarget == pl then S.followOn = false; followTarget = nil; return end
	if not vehicle then notify(T("needBind"), true) return end
	followTarget = pl; S.followOn = true
	log("follow " .. pl.Name)
end

local recent, seenAt = {}, {}
function seenPlayer(pl)
	if pl == lp then return end
	if not seenAt[pl.UserId] then seenAt[pl.UserId] = os.clock() end
	for i, e in ipairs(recent) do
		if e.id == pl.UserId then table.remove(recent, i) break end
	end
	table.insert(recent, 1, {id = pl.UserId, name = pl.Name, t = os.clock()})
	if #recent > 12 then table.remove(recent) end
end
for _, pl in ipairs(Players:GetPlayers()) do seenPlayer(pl) end

-- ===== Tema / yazı / şekil kayıtları =====
local C = {
	bg = Color3.fromRGB(242, 243, 245), card = Color3.new(1, 1, 1),
	text = Color3.fromRGB(25, 25, 28), sub = Color3.fromRGB(125, 125, 132),
	acc = accBase, off = Color3.fromRGB(205, 205, 212), btn = Color3.fromRGB(236, 238, 242),
}
local FONTS = {
	{"Gotham", Enum.Font.GothamMedium, Enum.Font.GothamBold},
	{"Source Sans", Enum.Font.SourceSans, Enum.Font.SourceSansBold},
	{"Ubuntu", Enum.Font.Ubuntu, Enum.Font.Ubuntu},
	{"Roboto", Enum.Font.Roboto, Enum.Font.Roboto},
	{"Nunito", Enum.Font.Nunito, Enum.Font.Nunito},
	{"Code", Enum.Font.Code, Enum.Font.Code},
	{"Michroma", Enum.Font.Michroma, Enum.Font.Michroma},
	{"Arcade", Enum.Font.Arcade, Enum.Font.Arcade},
}

local gui = Instance.new("ScreenGui")
gui.Name = "XMenu"
gui.ResetOnSpawn = false
gui.DisplayOrder = 999
gui.IgnoreGuiInset = true
local okParent = pcall(function() gui.Parent = (gethui and gethui()) or game:GetService("CoreGui") end)
if not okParent or not gui.Parent then gui.Parent = lp:WaitForChild("PlayerGui") end

function new(class, props, parent, noReg)
	local o = Instance.new(class)
	for k, v in pairs(props) do o[k] = v end
	o.Parent = parent
	if not noReg and (class == "TextLabel" or class == "TextButton" or class == "TextBox") then
		texts[#texts + 1] = {o, o.TextSize, o.Font == Enum.Font.GothamBold}
	end
	return o
end
function reg(list, o, fn) fn(); list[#list + 1] = {o, fn} end
function th(o, prop, key)
	reg(key == "acc" and accReg or themeReg, o, function() o[prop] = C[key] end)
end
function radiusFor(kind, base)
	if kind == "sw" then return UDim.new(0, base) end
	if S.shape == "square" then return UDim.new(0, 0) end
	if S.shape == "pill" and kind == "btn" then return UDim.new(0.5, 0) end
	return UDim.new(0, math.floor(base * S.radiusP / 100 + 0.5))
end
function round(o, r, kind)
	local c = new("UICorner", {CornerRadius = radiusFor(kind or "card", r)}, o)
	corners[#corners + 1] = {c, r, kind or "card"}
	return o
end
function strokeColor() return S.style == "gold" and Color3.fromRGB(255, 200, 40) or C.acc end
function stroke(o, thick)
	local s = new("UIStroke", {Thickness = thick or 1}, o)
	reg(accReg, s, function() s.Color = strokeColor() end)
	strokes[#strokes + 1] = s
	return s
end
function panel(f) panels[#panels + 1] = f return f end

function setAccent(c)
	C.acc = c
	for _, e in ipairs(accReg) do e[2]() end
end
function applyTheme()
	for _, list in ipairs({themeReg, accReg}) do
		for i = #list, 1, -1 do
			local e = list[i]
			if e[1]:IsDescendantOf(gui) then e[2]() else table.remove(list, i) end
		end
	end
end
function setBg(c)
	C.bg = c
	local dark = (0.299 * c.R + 0.587 * c.G + 0.114 * c.B) < 0.5
	local white, black = Color3.new(1, 1, 1), Color3.new(0, 0, 0)
	C.card = dark and c:Lerp(white, 0.08) or c:Lerp(white, 0.6)
	C.btn = dark and c:Lerp(white, 0.16) or c:Lerp(black, 0.05)
	C.off = dark and c:Lerp(white, 0.3) or c:Lerp(black, 0.15)
	C.text = dark and Color3.fromRGB(240, 240, 245) or Color3.fromRGB(25, 25, 28)
	C.sub = dark and Color3.fromRGB(165, 165, 175) or Color3.fromRGB(125, 125, 132)
	applyTheme()
end
function applyType()
	local f = FONTS[S.fontIdx] or FONTS[1]
	for i = #texts, 1, -1 do
		local e = texts[i]
		if e[1]:IsDescendantOf(gui) then
			e[1].Font = (e[3] or S.boldAll) and f[3] or f[2]
			e[1].TextSize = math.max(8, e[2] + S.typeDelta)
			e[1].LineHeight = S.lineH10 / 10
		else
			table.remove(texts, i)
		end
	end
end
function applyAlpha()
	for _, f in ipairs(panels) do f.BackgroundTransparency = S.alphaP / 100 end
end
function applyShape()
	for i = #corners, 1, -1 do
		local e = corners[i]
		if e[1]:IsDescendantOf(gui) then e[1].CornerRadius = radiusFor(e[3], e[2]) else table.remove(corners, i) end
	end
	for _, s in ipairs(strokes) do s.Thickness = S.strokeT end
end

-- ===== Sesler =====
local SND = {
	open = "rbxasset://sounds/swoosh.wav", click = "rbxasset://sounds/button.wav",
	err = "rbxasset://sounds/uuhhh.mp3", note = "rbxasset://sounds/electronicpingshort.wav",
	thunder = "rbxasset://sounds/impact_explosion_03.mp3",
}
local VOL = {open = "volOpen", click = "volClick", err = "volErr", note = "volNote", thunder = "volNote"}
local sounds = {}
for k, id in pairs(SND) do
	local s = Instance.new("Sound")
	s.SoundId = id
	s.Parent = gui
	sounds[k] = s
end
function sfx(k)
	if S.mute then return end
	local s = sounds[k]
	if s then s.Volume = S[VOL[k]] / 100; s:Play() end
end
local radio = Instance.new("Sound")
radio.Name = "XRadio"; radio.Looped = true; radio.Parent = gui

-- ===== UI bileşenleri =====
function isPress(i) return i.UserInputType == Enum.UserInputType.MouseButton1 or i.UserInputType == Enum.UserInputType.Touch end
function isMove(i) return i.UserInputType == Enum.UserInputType.MouseMovement or i.UserInputType == Enum.UserInputType.Touch end

function draggable(handle, target)
	local dragging, start, orig
	handle.InputBegan:Connect(function(i)
		if isPress(i) then
			dragging, start, orig = true, i.Position, target.Position
			i.Changed:Connect(function()
				if i.UserInputState == Enum.UserInputState.End then dragging = false end
			end)
		end
	end)
	on(UIS.InputChanged, function(i)
		if dragging and isMove(i) then
			local dd = i.Position - start
			target.Position = UDim2.new(orig.X.Scale, orig.X.Offset + dd.X, orig.Y.Scale, orig.Y.Offset + dd.Y)
		end
	end)
end

function label(par, text, size, ckey, font, h)
	local props = {
		Text = text, TextSize = size or 14, Font = font or Enum.Font.GothamMedium,
		TextXAlignment = Enum.TextXAlignment.Left, TextYAlignment = Enum.TextYAlignment.Top,
		TextWrapped = true, BackgroundTransparency = 1, Size = UDim2.new(1, 0, 0, (size or 14) + 6),
	}
	if h == "auto" then
		props.AutomaticSize = Enum.AutomaticSize.Y
		props.Size = UDim2.new(1, 0, 0, 0)
	elseif h then
		props.Size = UDim2.new(1, 0, 0, h)
	end
	local l = new("TextLabel", props, par)
	th(l, "TextColor3", ckey or "text")
	return l
end
function blabel(par, key, size, ckey, font, h)
	local l = label(par, "", size, ckey, font, h)
	bind(l, key)
	return l
end
function card(pg)
	local c = panel(round(new("Frame", {Size = UDim2.new(1, 0, 0, 0), AutomaticSize = Enum.AutomaticSize.Y}, pg), 16, "card"))
	th(c, "BackgroundColor3", "card")
	new("UIListLayout", {Padding = UDim.new(0, 6), SortOrder = Enum.SortOrder.LayoutOrder}, c)
	new("UIPadding", {
		PaddingLeft = UDim.new(0, 12), PaddingRight = UDim.new(0, 12),
		PaddingTop = UDim.new(0, 10), PaddingBottom = UDim.new(0, 10),
	}, c)
	return c
end

local toggleUpd, choiceUpd = {}, {}
function syncToggles() for _, f in ipairs(toggleUpd) do f(true) end end
function refreshAll()
	for _, f in ipairs(refreshers) do f() end
	for _, f in ipairs(choiceUpd) do f() end
	syncToggles()
end

function toggle(par, key, cb, labelKey)
	local r = new("Frame", {Size = UDim2.new(1, 0, 0, 32), BackgroundTransparency = 1}, par)
	local l = new("TextLabel", {
		Font = Enum.Font.GothamMedium, TextSize = 15, Text = "", TextXAlignment = Enum.TextXAlignment.Left,
		TextWrapped = true, BackgroundTransparency = 1, Size = UDim2.new(1, -60, 1, 0),
	}, r)
	th(l, "TextColor3", "text")
	bind(l, labelKey or key)
	local sw = round(new("TextButton", {
		Text = "", AutoButtonColor = false, Size = UDim2.fromOffset(46, 26), Position = UDim2.new(1, -46, 0.5, -13),
	}, r), 13, "sw")
	local k = round(new("Frame", {Size = UDim2.fromOffset(22, 22), BackgroundColor3 = Color3.new(1, 1, 1)}, sw), 11, "sw")
	local function upd(anim)
		local v = S[key]
		local col, pos = v and C.acc or C.off, UDim2.fromOffset(v and 22 or 2, 2)
		if anim then
			TweenService:Create(sw, TweenInfo.new(0.15), {BackgroundColor3 = col}):Play()
			TweenService:Create(k, TweenInfo.new(0.15), {Position = pos}):Play()
		else
			sw.BackgroundColor3 = col; k.Position = pos
		end
	end
	reg(accReg, sw, function() upd(false) end)
	toggleUpd[#toggleUpd + 1] = upd
	sw.MouseButton1Click:Connect(function()
		S[key] = not S[key]
		sfx("click")
		if cb then cb(S[key]) end
		syncToggles()
	end)
end

function btnRow(par, defs)
	local r = new("Frame", {Size = UDim2.new(1, 0, 0, 34), BackgroundTransparency = 1}, par)
	new("UIListLayout", {FillDirection = Enum.FillDirection.Horizontal, Padding = UDim.new(0, 6)}, r)
	local n = #defs
	for _, df in ipairs(defs) do
		local b = round(new("TextButton", {
			Text = "", Font = Enum.Font.GothamMedium, TextSize = 13, Size = UDim2.new(1 / n, -(6 * (n - 1)) / n, 1, 0),
		}, r), 12, "btn")
		th(b, "BackgroundColor3", "btn"); th(b, "TextColor3", "text")
		bind(b, df[1], "", df[3] or "")
		b.MouseButton1Click:Connect(function() sfx("click"); df[2](b) end)
	end
end

function choiceRow(par, sk, opts, cb)
	local per = 4
	for start = 1, #opts, per do
		local r = new("Frame", {Size = UDim2.new(1, 0, 0, 32), BackgroundTransparency = 1}, par)
		new("UIListLayout", {FillDirection = Enum.FillDirection.Horizontal, Padding = UDim.new(0, 6)}, r)
		local n = math.min(per, #opts - start + 1)
		for i = 0, n - 1 do
			local o = opts[start + i]
			local b = round(new("TextButton", {
				Text = "", Font = Enum.Font.GothamMedium, TextSize = 12, Size = UDim2.new(1 / n, -(6 * (n - 1)) / n, 1, 0),
			}, r), 12, "btn")
			bind(b, o[2])
			local function upd()
				local sel = S[sk] == o[1]
				b.BackgroundColor3 = sel and C.acc or C.btn
				b.TextColor3 = sel and Color3.new(1, 1, 1) or C.text
			end
			reg(accReg, b, upd)
			choiceUpd[#choiceUpd + 1] = upd
			b.MouseButton1Click:Connect(function()
				S[sk] = o[1]
				sfx("click")
				if cb then cb(o[1]) end
				for _, f in ipairs(choiceUpd) do f() end
			end)
		end
	end
end

function slider(par, key, min, max, fmt, cb)
	fmt = fmt or tostring
	local f = new("Frame", {Size = UDim2.new(1, 0, 0, 46), BackgroundTransparency = 1}, par)
	local t = label(f, "", 14)
	local bar = round(new("Frame", {Size = UDim2.new(1, -8, 0, 8), Position = UDim2.new(0, 4, 0, 32)}, f), 4, "sw")
	th(bar, "BackgroundColor3", "off")
	local fill = round(new("Frame", {Size = UDim2.new(0, 0, 1, 0)}, bar), 4, "sw")
	th(fill, "BackgroundColor3", "acc")
	local function sync()
		t.Text = T(key) .. ": " .. fmt(S[key])
		fill.Size = UDim2.new(math.clamp((S[key] - min) / (max - min), 0, 1), 0, 1, 0)
	end
	refreshers[#refreshers + 1] = sync
	sync()
	local hit = new("TextButton", {
		Text = "", BackgroundTransparency = 1, Size = UDim2.new(1, 0, 0, 28), Position = UDim2.new(0, 0, 0, 20),
	}, f)
	local sf = par:FindFirstAncestorOfClass("ScrollingFrame")
	local drag = false
	local function upd(x)
		local a = math.clamp((x - bar.AbsolutePosition.X) / bar.AbsoluteSize.X, 0, 1)
		S[key] = math.floor(min + (max - min) * a + 0.5)
		for _, fn in ipairs(refreshers) do fn() end
		if cb then cb(S[key]) end
	end
	hit.InputBegan:Connect(function(i)
		if isPress(i) then
			drag = true
			if sf then sf.ScrollingEnabled = false end
			upd(i.Position.X)
		end
	end)
	on(UIS.InputChanged, function(i) if drag and isMove(i) then upd(i.Position.X) end end)
	on(UIS.InputEnded, function(i)
		if drag and isPress(i) then
			drag = false
			if sf then sf.ScrollingEnabled = true end
		end
	end)
end

function textbox(par, phKey, h, multi)
	local b = round(new("TextBox", {
		Text = "", ClearTextOnFocus = false, Font = Enum.Font.GothamMedium, TextSize = 13,
		TextXAlignment = Enum.TextXAlignment.Left, TextYAlignment = multi and Enum.TextYAlignment.Top or Enum.TextYAlignment.Center,
		TextWrapped = multi or false, MultiLine = multi or false, Size = UDim2.new(1, 0, 0, h or 34),
	}, par), 10, "btn")
	th(b, "BackgroundColor3", "btn"); th(b, "TextColor3", "text"); th(b, "PlaceholderColor3", "sub")
	new("UIPadding", {PaddingLeft = UDim.new(0, 8), PaddingTop = UDim.new(0, 4)}, b)
	if phKey then
		local function f() b.PlaceholderText = T(phKey) end
		refreshers[#refreshers + 1] = f
		f()
	end
	return b
end

function swatchRow(par, key, palette, setter)
	blabel(par, key, 13, "sub")
	local r = new("Frame", {Size = UDim2.new(1, 0, 0, 26), BackgroundTransparency = 1}, par)
	new("UIListLayout", {FillDirection = Enum.FillDirection.Horizontal, Padding = UDim.new(0, 4)}, r)
	for _, c in ipairs(palette) do
		local b = round(new("TextButton", {Text = "", BackgroundColor3 = c, Size = UDim2.fromOffset(28, 26)}, r), 8, "btn")
		b.MouseButton1Click:Connect(function() sfx("click"); setter(c) end)
	end
end
local PAL = {
	Color3.fromRGB(255, 0, 80), Color3.fromRGB(255, 140, 0), Color3.fromRGB(255, 230, 0), Color3.fromRGB(0, 200, 110),
	Color3.fromRGB(0, 200, 255), Color3.fromRGB(60, 90, 255), Color3.fromRGB(170, 60, 255), Color3.fromRGB(255, 255, 255),
}
local BGPAL = {
	Color3.fromRGB(242, 243, 245), Color3.fromRGB(24, 26, 32), Color3.fromRGB(16, 24, 48), Color3.fromRGB(36, 20, 56),
	Color3.fromRGB(14, 36, 28), Color3.fromRGB(46, 16, 24), Color3.fromRGB(60, 62, 68),
}

function makeBars(par, n, h)
	local f = new("Frame", {Size = UDim2.new(1, 0, 0, h), BackgroundTransparency = 1}, par)
	local bars = {}
	for i = 1, n do
		local b = new("Frame", {
			BorderSizePixel = 0, AnchorPoint = Vector2.new(0, 1), Position = UDim2.new((i - 1) / n, 1, 1, 0),
			Size = UDim2.new(1 / n, -2, 0, 2),
		}, f)
		th(b, "BackgroundColor3", "acc")
		bars[i] = b
	end
	return bars
end
function setBars(bars, hist, maxv, h)
	local n = #bars
	for i = 1, n do
		local v = hist[#hist - n + i]
		local px = v and math.max(2, math.floor(math.clamp(v / maxv, 0, 1) * h)) or 2
		bars[i].Size = UDim2.new(1 / n, -2, 0, px)
	end
end
-- >>> 1. PARÇA BİTTİ. 2. PARÇAYI HEMEN ALTINA YAPIŞTIR <<< -- ===== (2/3) Ana pencere =====
local W, H = 540, 330
local win = panel(round(new("Frame", {
	Size = UDim2.fromOffset(W, H), AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromScale(0.5, 0.5),
	BorderSizePixel = 0, Visible = false,
}, gui), 22, "card"))
th(win, "BackgroundColor3", "bg")
local winStroke = stroke(win, S.strokeT)
local winGrad = new("UIGradient", {
	Enabled = false, Rotation = 45,
	Transparency = NumberSequence.new({NumberSequenceKeypoint.new(0, 0), NumberSequenceKeypoint.new(1, 0.35)}),
}, win)
local winScale = new("UIScale", {Scale = 0.5}, win)
scalables[#scalables + 1] = winScale

local header = new("Frame", {Size = UDim2.new(1, 0, 0, 46), BackgroundTransparency = 1}, win)
local titleL = new("TextLabel", {
	Text = "", RichText = true, Font = Enum.Font.GothamBold, TextSize = 20, TextXAlignment = Enum.TextXAlignment.Left,
	BackgroundTransparency = 1, Position = UDim2.fromOffset(14, 3), Size = UDim2.fromOffset(120, 24),
}, header)
th(titleL, "TextColor3", "text")
bind(titleL, "hubTitle")
local byL = new("TextLabel", {
	Text = "by Rip_deathiscoming", Font = Enum.Font.GothamMedium, TextSize = 10, TextXAlignment = Enum.TextXAlignment.Left,
	BackgroundTransparency = 1, Position = UDim2.fromOffset(15, 27), Size = UDim2.fromOffset(130, 14),
}, header)
th(byL, "TextColor3", "sub")
draggable(header, win)

local hdrInfo = new("TextLabel", {
	Text = "", Font = Enum.Font.GothamMedium, TextSize = 11, TextXAlignment = Enum.TextXAlignment.Left,
	BackgroundTransparency = 1, Position = UDim2.new(0, 16, 1, -22), Size = UDim2.new(1, -32, 0, 16),
}, win)
th(hdrInfo, "TextColor3", "sub")

function hbtn(text, fromRight, cb, red)
	local b = round(new("TextButton", {
		Text = text, Font = Enum.Font.GothamBold, TextSize = 14, Size = UDim2.fromOffset(26, 26),
		Position = UDim2.new(1, -fromRight, 0, 10),
	}, header), 13, "sw")
	th(b, "BackgroundColor3", "btn")
	if red then b.TextColor3 = Color3.fromRGB(255, 70, 70) else th(b, "TextColor3", "text") end
	b.MouseButton1Click:Connect(function() sfx("click"); cb() end)
end

-- 4 logo (üst menü)
function mkIcon(kind, btn)
	local ic = {fills = {}, holes = {}, strokes = {}}
	local function fr(w, h, x, y, rot, list, rad)
		local f = new("Frame", {
			Size = UDim2.fromOffset(w, h), AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromOffset(17 + x, 17 + y),
			Rotation = rot or 0, BorderSizePixel = 0,
		}, btn, true)
		if rad then new("UICorner", {CornerRadius = UDim.new(0, rad)}, f, true) end
		list[#list + 1] = f
		return f
	end
	if kind == 1 then
		for _, y in ipairs({-8, 0, 8}) do
			fr(4, 4, -9, y, 0, ic.fills, 2)
			fr(14, 3, 4, y, 0, ic.fills, 1)
		end
	elseif kind == 2 then
		local o = fr(18, 22, 0, 0, 0, {}, 4)
		o.BackgroundTransparency = 1
		ic.strokes[#ic.strokes + 1] = new("UIStroke", {Thickness = 2}, o, true)
		for _, y in ipairs({-5, 0, 5}) do fr(10, 2, 0, y, 0, ic.fills, 1) end
	elseif kind == 3 then
		fr(22, 16, 0, -2, 0, ic.fills, 6)
		fr(7, 7, -6, 7, 45, ic.fills, 1)
		for _, x in ipairs({-5, 0, 5}) do fr(3, 3, x, -2, 0, ic.holes, 2) end
	else
		for _, r in ipairs({0, 45, 90, 135}) do fr(4, 25, 0, 0, r, ic.fills, 1) end
		fr(16, 16, 0, 0, 0, ic.fills, 8)
		fr(7, 7, 0, 0, 0, ic.holes, 4)
	end
	return ic
end
local navFns = {}
for i = 1, 4 do
	local nb = round(new("TextButton", {
		Text = "", Size = UDim2.fromOffset(34, 34), Position = UDim2.fromOffset(150 + (i - 1) * 40, 6),
	}, header), 11, "btn")
	local ic = mkIcon(i, nb)
	local function upd()
		local sel = curSec == i
		nb.BackgroundColor3 = sel and C.acc or C.btn
		local fc = sel and Color3.new(1, 1, 1) or C.acc
		for _, f in ipairs(ic.fills) do f.BackgroundColor3 = fc end
		for _, s in ipairs(ic.strokes) do s.Color = fc end
		for _, hh in ipairs(ic.holes) do hh.BackgroundColor3 = nb.BackgroundColor3 end
	end
	navFns[#navFns + 1] = upd
	reg(accReg, nb, upd)
	nb.MouseButton1Click:Connect(function() sfx("click"); showSection(i) end)
end

-- bölümler (her bölümün kendi sekme listesi) — artık geçişte hafif kayma animasyonu var
local sections = {}
function buildSection(idx, keys)
	local fr = new("Frame", {
		Position = UDim2.fromOffset(0, 52), Size = UDim2.new(1, 0, 1, -76), BackgroundTransparency = 1, Visible = false,
	}, win)
	local side = new("ScrollingFrame", {
		Position = UDim2.fromOffset(8, 0), Size = UDim2.new(0, 124, 1, 0), BackgroundTransparency = 1,
		BorderSizePixel = 0, ScrollBarThickness = 3, CanvasSize = UDim2.new(), AutomaticCanvasSize = Enum.AutomaticSize.Y,
	}, fr)
	new("UIListLayout", {Padding = UDim.new(0, 4)}, side)
	local content = new("Frame", {
		Position = UDim2.fromOffset(138, 0), Size = UDim2.new(1, -146, 1, 0), BackgroundTransparency = 1, ClipsDescendants = true,
	}, fr)
	local sec = {frame = fr, pages = {}, upd = {}, cur = 1, keys = keys}
	for i, k in ipairs(keys) do
		local b = round(new("TextButton", {
			Text = "", Font = Enum.Font.GothamMedium, TextSize = 13, TextXAlignment = Enum.TextXAlignment.Left,
			Size = UDim2.new(1, -4, 0, 32),
		}, side), 12, "btn")
		new("UIPadding", {PaddingLeft = UDim.new(0, 10)}, b)
		bind(b, k, string.format("%02d  ", i))
		local function upd()
			local sel = sec.cur == i
			b.BackgroundColor3 = sel and C.acc or C.btn
			b.TextColor3 = sel and Color3.new(1, 1, 1) or C.text
		end
		sec.upd[i] = upd
		reg(accReg, b, upd)
		local pg = new("ScrollingFrame", {
			Size = UDim2.fromScale(1, 1), BackgroundTransparency = 1, BorderSizePixel = 0, ScrollBarThickness = 3,
			CanvasSize = UDim2.new(), AutomaticCanvasSize = Enum.AutomaticSize.Y, Visible = false,
		}, content)
		new("UIListLayout", {Padding = UDim.new(0, 8), SortOrder = Enum.SortOrder.LayoutOrder}, pg)
		new("UIPadding", {PaddingRight = UDim.new(0, 6), PaddingBottom = UDim.new(0, 8)}, pg)
		sec.pages[i] = pg
		b.MouseButton1Click:Connect(function() sfx("click"); selectTab(idx, i) end)
	end
	sections[idx] = sec
	return sec
end
function selectTab(si, n)
	local sec = sections[si]
	sec.cur = n
	for j, pg in ipairs(sec.pages) do
		if j == n then
			pg.Position = UDim2.fromOffset(14, 0)
			pg.Visible = true
			TweenService:Create(pg, TweenInfo.new(0.18, Enum.EasingStyle.Quad, Enum.EasingDirection.Out), {Position = UDim2.fromOffset(0, 0)}):Play()
		else
			pg.Visible = false
		end
		sec.upd[j]()
	end
end
function showSection(i)
	curSec = i
	for j, s in ipairs(sections) do
		if j == i then
			s.frame.Position = UDim2.fromOffset(0, 60)
			s.frame.Visible = true
			TweenService:Create(s.frame, TweenInfo.new(0.2, Enum.EasingStyle.Quad, Enum.EasingDirection.Out), {Position = UDim2.fromOffset(0, 52)}):Play()
		else
			s.frame.Visible = false
		end
	end
	for _, f in ipairs(navFns) do f() end
end
function gotoTab(si, n) showSection(si); selectTab(si, n) end

local FLN = buildSection(1, {"tMove", "tRoutes", "tPlayers", "tLook", "tWorld", "tGuard", "tChar", "tMusic", "tPerf", "tHealth", "tSearch", "tFling", "tMulti", "tEsp"})
local NOT = buildSection(2, {"nProfile", "nNotes", "nLog"})
local CHT = buildSection(3, {"cQuick", "cTpl", "cGen"})
local SET = buildSection(4, {"sTheme", "sScreen", "sText", "sSound", "sProfiles", "sAdv"})
local A, N, Cc, St = FLN.pages, NOT.pages, CHT.pages, SET.pages

-- ===== Kompakt pill =====
local pill = panel(round(new("Frame", {
	Size = UDim2.fromOffset(236, 30), Position = UDim2.fromOffset(20, 60), Visible = false,
}, gui), 15, "card"))
th(pill, "BackgroundColor3", "card")
stroke(pill, 1)
local pillTxt = new("TextLabel", {
	Text = "", Font = Enum.Font.GothamBold, TextSize = 12, BackgroundTransparency = 1,
	Position = UDim2.fromOffset(10, 0), Size = UDim2.new(1, -70, 1, 0),
}, pill)
th(pillTxt, "TextColor3", "text")
local pillStop = round(new("TextButton", {
	Text = "■", Font = Enum.Font.GothamBold, TextSize = 12, TextColor3 = Color3.new(1, 1, 1),
	BackgroundColor3 = Color3.fromRGB(230, 40, 40), Size = UDim2.fromOffset(24, 24), Position = UDim2.new(1, -58, 0.5, -12),
}, pill), 12, "sw")
local pillBtn = round(new("TextButton", {
	Text = "▢", Font = Enum.Font.GothamBold, TextSize = 13, TextColor3 = Color3.new(1, 1, 1),
	Size = UDim2.fromOffset(24, 24), Position = UDim2.new(1, -30, 0.5, -12),
}, pill), 12, "sw")
th(pillBtn, "BackgroundColor3", "acc")
draggable(pillTxt, pill)

function showWin()
	win.Visible = true
	local s = 1
	for _, sc in ipairs(scalables) do s = sc.Scale break end
	if S.openAnim == "slide" then
		win.Position = UDim2.new(-0.4, 0, 0.5, 0)
		TweenService:Create(win, TweenInfo.new(0.45, Enum.EasingStyle.Quint), {Position = UDim2.fromScale(0.5, 0.5)}):Play()
	else
		win.Position = UDim2.fromScale(0.5, 0.5)
		win.Rotation = -4
		winScale.Scale = s * 0.5
		TweenService:Create(winScale, TweenInfo.new(0.4, Enum.EasingStyle.Back), {Scale = s}):Play()
		TweenService:Create(win, TweenInfo.new(0.4, Enum.EasingStyle.Back), {Rotation = 0}):Play()
	end
	sfx("open")
end
function setCompact(v)
	if v then
		pill.Position = UDim2.fromOffset(win.AbsolutePosition.X, win.AbsolutePosition.Y)
		win.Visible = false; pill.Visible = true
	else
		win.Position = UDim2.fromOffset(pill.AbsolutePosition.X + win.AbsoluteSize.X / 2, pill.AbsolutePosition.Y + win.AbsoluteSize.Y / 2)
		pill.Visible = false; win.Visible = true
	end
end
pillBtn.MouseButton1Click:Connect(function() sfx("click"); setCompact(false) end)

-- ===== Fly yön paneli =====
local pad = panel(round(new("Frame", {
	Size = UDim2.fromOffset(240, 104), AnchorPoint = Vector2.new(1, 1), Position = UDim2.new(1, -14, 1, -14), Visible = false,
}, gui), 18, "card"))
th(pad, "BackgroundColor3", "bg")
stroke(pad, 1)
local padScale = new("UIScale", {Scale = 1}, pad)
scalables[#scalables + 1] = padScale
local padHead = new("TextLabel", {
	Text = "", Font = Enum.Font.GothamBold, TextSize = 13, BackgroundTransparency = 1, Size = UDim2.new(1, 0, 0, 24),
}, pad)
th(padHead, "TextColor3", "sub")
bind(padHead, "padTitle")
draggable(padHead, pad)
function holdBtn(text, key, x, y, w, tkey)
	local b = round(new("TextButton", {
		Text = text, Font = Enum.Font.GothamBold, TextSize = tkey and 12 or 15, AutoButtonColor = false,
		Size = UDim2.fromOffset(w or 44, 34), Position = UDim2.fromOffset(x, y),
	}, pad), 12, "btn")
	th(b, "BackgroundColor3", "card"); th(b, "TextColor3", "text")
	if tkey then bind(b, tkey) end
	b.InputBegan:Connect(function(i) if isPress(i) then dirs[key] = true; b.BackgroundColor3 = C.acc end end)
	b.InputEnded:Connect(function(i) if isPress(i) then dirs[key] = false; b.BackgroundColor3 = C.card end end)
end
holdBtn("▲", "f", 56, 28); holdBtn("◀", "l", 8, 66); holdBtn("▼", "b", 56, 66); holdBtn("▶", "r", 104, 66)
holdBtn("", "u", 168, 28, 64, "up"); holdBtn("", "d", 168, 66, 64, "down")

-- ===== Toast bildirimleri (sağ alttan kayar) =====
local toastHolder = new("Frame", {
	Size = UDim2.fromOffset(250, 300), AnchorPoint = Vector2.new(1, 1), Position = UDim2.new(1, -12, 1, -130),
	BackgroundTransparency = 1, ZIndex = 30,
}, gui)
new("UIListLayout", {
	Padding = UDim.new(0, 6), VerticalAlignment = Enum.VerticalAlignment.Bottom, HorizontalAlignment = Enum.HorizontalAlignment.Right,
}, toastHolder)
function toast(text, err)
	local w = new("Frame", {Size = UDim2.new(1, 0, 0, 38), BackgroundTransparency = 1, ZIndex = 30}, toastHolder)
	local inner = round(new("Frame", {Size = UDim2.fromScale(1, 1), Position = UDim2.new(1.3, 0, 0, 0), ZIndex = 30}, w), 10, "card")
	th(inner, "BackgroundColor3", "card")
	local bar = new("Frame", {Size = UDim2.new(0, 4, 1, 0), BorderSizePixel = 0, ZIndex = 31}, inner)
	if err then bar.BackgroundColor3 = Color3.fromRGB(230, 60, 60) else th(bar, "BackgroundColor3", "acc") end
	local l = new("TextLabel", {
		Text = text, Font = Enum.Font.GothamMedium, TextSize = 12, TextWrapped = true, BackgroundTransparency = 1,
		TextXAlignment = Enum.TextXAlignment.Left, Position = UDim2.fromOffset(12, 0), Size = UDim2.new(1, -16, 1, 0), ZIndex = 31,
	}, inner)
	th(l, "TextColor3", "text")
	TweenService:Create(inner, TweenInfo.new(0.3, Enum.EasingStyle.Quint), {Position = UDim2.new(0, 0, 0, 0)}):Play()
	task.delay(3, function()
		local t = TweenService:Create(inner, TweenInfo.new(0.3), {Position = UDim2.new(1.3, 0, 0, 0)})
		t:Play()
		t.Completed:Wait()
		w:Destroy()
	end)
end

-- ===== Kısayol mini panelleri =====
local minis, miniLbls = {}, {}
function makeMini(name, titleKey, x, y, build)
	local f = panel(round(new("Frame", {
		Size = UDim2.fromOffset(230, 0), AutomaticSize = Enum.AutomaticSize.Y, Position = UDim2.fromOffset(x, y), Visible = false,
	}, gui), 16, "card"))
	th(f, "BackgroundColor3", "bg")
	stroke(f, 1)
	scalables[#scalables + 1] = new("UIScale", {Scale = 1}, f)
	new("UIListLayout", {Padding = UDim.new(0, 6), SortOrder = Enum.SortOrder.LayoutOrder}, f)
	new("UIPadding", {PaddingLeft = UDim.new(0, 10), PaddingRight = UDim.new(0, 10), PaddingTop = UDim.new(0, 8), PaddingBottom = UDim.new(0, 10)}, f)
	local head = new("Frame", {Size = UDim2.new(1, 0, 0, 26), BackgroundTransparency = 1}, f)
	local tl = new("TextLabel", {
		Text = "", Font = Enum.Font.GothamBold, TextSize = 14, TextXAlignment = Enum.TextXAlignment.Left,
		BackgroundTransparency = 1, Size = UDim2.new(1, -30, 1, 0),
	}, head)
	th(tl, "TextColor3", "text")
	bind(tl, titleKey)
	local xb = round(new("TextButton", {
		Text = "×", Font = Enum.Font.GothamBold, TextSize = 16, Size = UDim2.fromOffset(24, 24), Position = UDim2.new(1, -24, 0, 1),
	}, head), 12, "sw")
	th(xb, "BackgroundColor3", "btn"); th(xb, "TextColor3", "text")
	xb.MouseButton1Click:Connect(function() sfx("click"); f.Visible = false end)
	draggable(head, f)
	build(f)
	minis[name] = f
end
function openMini(name)
	local f = minis[name]
	if f then f.Visible = not f.Visible end
end

-- ===== Ölçek / cihaz / geri getir tuşu =====
function isPhone()
	if S.device == "phone" then return true elseif S.device == "pc" then return false end
	return UIS.TouchEnabled and not UIS.KeyboardEnabled
end
function effScale()
	local vp = cam.ViewportSize
	local s = S.scaleP / 100
	if S.adaptive then s = s * math.min(1, (vp.X * 0.94) / W, (vp.Y * 0.9) / H) end
	if isPhone() then s = s * 0.9 end
	return math.max(0.4, s)
end
function applyScale()
	local s = effScale()
	for _, sc in ipairs(scalables) do sc.Scale = s end
end
local restoreBtn = round(new("TextButton", {
	Text = "X", Font = Enum.Font.GothamBold, TextSize = 16, TextColor3 = Color3.fromRGB(255, 60, 60),
	BackgroundTransparency = 0.2, Size = UDim2.fromOffset(34, 34), ZIndex = 20,
}, gui), 17, "sw")
th(restoreBtn, "BackgroundColor3", "card")
stroke(restoreBtn, 1)
function placeRestore()
	local c = S.corner
	local right = (c == "br" or c == "tr")
	local bottom = (c == "bl" or c == "br")
	restoreBtn.AnchorPoint = Vector2.new(right and 1 or 0, bottom and 1 or 0)
	restoreBtn.Position = UDim2.new(right and 1 or 0, right and -12 or 12, bottom and 1 or 0, bottom and -12 or 60)
end
function applyDevice(setDefaults)
	if setDefaults then S.corner = isPhone() and "tr" or "bl" end
	placeRestore()
	applyScale()
end
function bringBack()
	if not introDone then return end
	pill.Visible = false
	applyScale()
	showWin()
end
restoreBtn.MouseButton1Click:Connect(bringBack)

function stopAll()
	for _, k in ipairs(FEATURES) do S[k] = false end
	S.autoAB = false; S.autoCD = false; S.weather = "clear"; S.filter = "off"
	followTarget = nil
	flingTarget = nil; burstUntil = 0
	multiQueue = {}; multiSel = {}; multiUntil = 0; multiIdx = 1
	frameTarget = nil
	job, hold = nil, nil
	orb.on = false
	for k in pairs(dirs) do dirs[k] = false end
	pad.Visible = false
	restoreCollide(); restorePaint(); restoreNeon(); setFire(false); killGlow(); clearAura(); clearEsp()
	applyWorld(); applyChar()
	if specTarget then setSpectate(nil) end
	refreshAll()
end
function closeMenu()
	stopAll()
	win.Visible = false
	pill.Visible = false
	for _, m in pairs(minis) do m.Visible = false end
end
function shutdown()
	stopAll()
	saveData()
	for _, c in ipairs(conns) do c:Disconnect() end
	radio:Stop()
	cc:Destroy(); flashFx:Destroy(); wxPart:Destroy()
	gui:Destroy()
end

function applyStyleVisual()
	winGrad.Enabled = (S.style == "glass")
	applyAlpha(); applyShape(); setAccent(C.acc)
end
function applyStyle()
	local st = S.style
	if st == "flat" then S.alphaP, S.strokeT = 0, 1
	elseif st == "glass" then S.alphaP, S.strokeT = 40, 2
	elseif st == "neon" then S.alphaP, S.strokeT = 10, 3
	elseif st == "gold" then S.alphaP, S.strokeT = 0, 3 end
	refreshAll()
	applyStyleVisual()
end
function applyAll()
	accBase = Color3.fromRGB(S.accR, S.accG, S.accB)
	if not S.menuRGB then setAccent(accBase) end
	if not S.bgRGB then setBg(Color3.fromRGB(S.bgR, S.bgG, S.bgB)) end
	applyDevice(false)
	applyType(); relang(); applyStyleVisual(); refreshAll()
end

-- ============ SAYFALAR ============
-- FLN 1: Hareket
do
	local c = card(A[1])
	toggle(c, "fly", function(v)
		pad.Visible = v
		if not v then for k in pairs(dirs) do dirs[k] = false end end
	end)
	slider(c, "speed", 10, 500)
	toggle(c, "noclip")
	toggle(c, "spin")
	slider(c, "spinPower", 10, 10000)
	toggle(c, "driveAssist")
	blabel(c, "hintDrive", 12, "sub", nil, 44)
	blabel(c, "hintFly", 12, "sub", nil, 30)
	btnRow(c, {{"miniQuick", function() openMini("quick") end}})
end

-- FLN 2: Rotalar + Orbit + Geri Dön
function routeCard(pg, titleKey, a, b, autoKey)
	local c = card(pg)
	blabel(c, titleKey, 15, "text", Enum.Font.GothamBold)
	btnRow(c, {{"save", function() savePoint(a) end, "  " .. a}, {"save", function() savePoint(b) end, "  " .. b}})
	btnRow(c, {{"go", function() go({a}, false) end, "  " .. a}, {"go", function() go({b}, false) end, "  " .. b}})
	toggle(c, autoKey, function(v)
		if v then autoCheck() elseif job and job.route == autoKey then job = nil end
	end, "autoRoute")
	btnRow(c, {{"stop", function() job = nil end}})
end
routeCard(A[2], "route12", 1, 2, "autoAB")
routeCard(A[2], "route34", 3, 4, "autoCD")
do
	local c = card(A[2])
	blabel(c, "hintRoutes", 12, "sub", nil, 30)
	slider(c, "speed", 10, 500)
	slider(c, "dwell10", 0, 30, function(v) return (v / 10) .. " s" end)
	btnRow(c, {{"miniRoutes", function() openMini("routes") end}})
	local o = card(A[2])
	blabel(o, "orbit", 15, "text", Enum.Font.GothamBold)
	toggle(o, "orbit", function(v) if not v then hold = nil end end)
	slider(o, "orbitR", 20, 300)
	slider(o, "orbitS", 1, 30)
	btnRow(o, {{"centerHere", function()
		local h = myHRP()
		if h then orb.center = h.Position; orb.on = false; notify(T("centerSet")) end
	end}})
	local r = card(A[2])
	btnRow(r, {{"setStart", function()
		local pos = vehicle and vehicle:GetPivot().Position or (myHRP() and myHRP().Position)
		if pos then points[0] = pos; notify(T("startSaved")) end
	end}})
	btnRow(r, {{"goStart", function() go({0}, false) end}})
end

-- FLN 3: Oyuncular + Radar
local pfilter, plist
local dots, radarTxt = {}, nil
function buildPlayers()
	if not plist then return end
	for _, ch in ipairs(plist:GetChildren()) do
		if ch:IsA("Frame") then ch:Destroy() end
	end
	local q = pfilter and pfilter.Text:lower() or ""
	for _, pl in ipairs(Players:GetPlayers()) do
		if pl ~= lp and (q == "" or string.find(pl.Name:lower(), q, 1, true) or string.find(pl.DisplayName:lower(), q, 1, true)) then
			local r = new("Frame", {Size = UDim2.new(1, 0, 0, 34), BackgroundTransparency = 1}, plist)
			local nl = new("TextLabel", {
				Text = pl.Name, Font = Enum.Font.GothamMedium, TextSize = 12, TextTruncate = Enum.TextTruncate.AtEnd,
				TextXAlignment = Enum.TextXAlignment.Left, BackgroundTransparency = 1, Size = UDim2.new(1, -228, 1, 0),
			}, r)
			th(nl, "TextColor3", "text")
			local acts = {
				{"toCar", function() tpVeh(pl) end}, {"toMe", function() tpMe(pl) end},
				{"watch", function() setSpectate(pl) end}, {"follow", function() followPl(pl) end},
			}
			for n, df in ipairs(acts) do
				local b = round(new("TextButton", {
					Text = "", Font = Enum.Font.GothamMedium, TextSize = 11,
					Size = UDim2.fromOffset(54, 28), Position = UDim2.new(1, -(5 - n) * 57, 0.5, -14),
				}, r), 10, "btn")
				th(b, "BackgroundColor3", "btn"); th(b, "TextColor3", "text")
				bind(b, df[1])
				b.MouseButton1Click:Connect(function() sfx("click"); df[2]() end)
			end
		end
	end
end
do
	local c = card(A[3])
	pfilter = textbox(c, "searchPlayer", 32)
	pfilter:GetPropertyChangedSignal("Text"):Connect(buildPlayers)
	btnRow(c, {{"refresh", function() buildPlayers() end}, {"unfollow", function()
		S.followOn = false; followTarget = nil
		if specTarget then setSpectate(nil) end
		refreshAll()
	end}})
	plist = new("Frame", {Size = UDim2.new(1, 0, 0, 0), AutomaticSize = Enum.AutomaticSize.Y, BackgroundTransparency = 1}, c)
	new("UIListLayout", {Padding = UDim.new(0, 4)}, plist)
	local f = card(A[3])
	slider(f, "followDist", 15, 100)
	local rd = card(A[3])
	toggle(rd, "radar")
	slider(rd, "range", 50, 1000)
	local holder = new("Frame", {Size = UDim2.new(1, 0, 0, 164), BackgroundTransparency = 1}, rd)
	local rf = round(new("Frame", {
		Size = UDim2.fromOffset(160, 160), Position = UDim2.new(0.5, -80, 0, 2), BackgroundColor3 = Color3.fromRGB(14, 24, 20),
		ClipsDescendants = true,
	}, holder), 80, "sw")
	local rs = new("UIStroke", {Thickness = 2}, rf)
	th(rs, "Color", "acc")
	local l1 = new("Frame", {Size = UDim2.new(1, 0, 0, 1), Position = UDim2.new(0, 0, 0.5, 0), BackgroundTransparency = 0.6, BorderSizePixel = 0}, rf)
	local l2 = new("Frame", {Size = UDim2.new(0, 1, 1, 0), Position = UDim2.new(0.5, 0, 0, 0), BackgroundTransparency = 0.6, BorderSizePixel = 0}, rf)
	th(l1, "BackgroundColor3", "acc"); th(l2, "BackgroundColor3", "acc")
	round(new("Frame", {Size = UDim2.fromOffset(8, 8), Position = UDim2.new(0.5, -4, 0.5, -4), BackgroundColor3 = Color3.new(1, 1, 1)}, rf), 4, "sw")
	for i = 1, 24 do
		dots[i] = round(new("Frame", {Size = UDim2.fromOffset(6, 6), BackgroundColor3 = Color3.new(1, 0, 0), Visible = false}, rf), 3, "sw")
	end
	radarTxt = label(rd, "", 12, "text", nil, "auto")
end

-- FLN 4: Görünüm
do
	local function chk() if not (S.rgb or S.rainbow or S.colorAnim) then restorePaint() end end
	local c = card(A[4])
	toggle(c, "rgb", chk); toggle(c, "rainbow", chk); toggle(c, "colorAnim", chk)
	slider(c, "rgbSpeed", 1, 10)
	swatchRow(c, "colorA", PAL, function(col) colA = col end)
	swatchRow(c, "colorB", PAL, function(col) colB = col end)
	local n = card(A[4])
	toggle(n, "neon", function(v) if not v then restoreNeon() end end)
	toggle(n, "glow")
	slider(n, "glowB", 1, 10)
	toggle(n, "fire", function(v) setFire(v) end)
	local a = card(A[4])
	toggle(a, "aura", function() applyAura() end)
	blabel(a, "auraL", 13, "sub")
	choiceRow(a, "auraType", {{"neon", "aNeon"}, {"spark", "aSpark"}, {"fire", "aFire"}, {"ice", "aIce"}, {"rainbow", "aRainbow"}}, applyAura)
	blabel(a, "hintFire", 12, "sub", nil, 30)
end

-- FLN 5: Dünya
do
	local c = card(A[5])
	toggle(c, "timeOn", applyWorld)
	slider(c, "clock10", 0, 240, function(v) return string.format("%02d:%02d", v // 10, math.floor((v % 10) * 6)) end, applyWorld)
	local function setClock(v) S.clock10 = v; S.timeOn = true; refreshAll(); applyWorld() end
	btnRow(c, {
		{"pMorning", function() setClock(70) end}, {"pNoon", function() setClock(120) end},
		{"pEve", function() setClock(180) end}, {"pNight", function() setClock(0) end},
	})
	blabel(c, "filterL", 13, "sub")
	choiceRow(c, "filter", {{"off", "fOff"}, {"day", "fDay"}, {"night", "fNight"}, {"sunset", "fSunset"}}, applyWorld)
	blabel(c, "weatherL", 13, "sub")
	choiceRow(c, "weather", {{"clear", "wClear"}, {"rain", "wRain"}, {"storm", "wStorm"}, {"fog", "wFog"}, {"snow", "wSnow"}}, applyWorld)
	slider(c, "wxInt", 1, 10, nil, applyWorld)
	toggle(c, "lightning")
	blabel(c, "hintWorld", 12, "sub", nil, 30)
end

-- FLN 6: Koruma + Araç monitörü
local monLbl
do
	local c = card(A[6])
	toggle(c, "antifall", function() safeCF = nil end)
	local p = card(A[6])
	toggle(p, "proxAlarm")
	toggle(p, "shield")
	slider(p, "proxDist", 10, 200)
	toggle(p, "proxEscape")
	blabel(p, "hintGuard", 12, "sub", nil, 44)
	local m = card(A[6])
	monLbl = label(m, "", 13, "text", nil, "auto")
	btnRow(m, {{"miniMon", function() openMini("mon") end}})
end

-- FLN 7: Karakter
do
	local c = card(A[7])
	toggle(c, "wsOn", applyChar); slider(c, "ws", 16, 300, nil, applyChar)
	toggle(c, "jpOn", applyChar); slider(c, "jp", 50, 500, nil, applyChar)
	local b = card(A[7])
	for _, k in ipairs({"bodyH", "bodyW", "bodyD", "bodyHead"}) do
		slider(b, k, 50, 200, function(v) return v .. "%" end, applyBody)
	end
	btnRow(b, {{"reset", function()
		S.bodyH, S.bodyW, S.bodyD, S.bodyHead = 100, 100, 100, 100
		refreshAll(); applyBody()
	end}})
	blabel(b, "hintChar", 12, "sub", nil, 44)
end

-- FLN 8: Müzik
local radioLbl
do
	local c = card(A[8])
	local box = textbox(c, nil, 34)
	box.PlaceholderText = "rbxassetid ID"
	btnRow(c, {
		{"play", function()
			local id = box.Text:gsub("%D", "")
			if id == "" then return end
			radio.SoundId = "rbxassetid://" .. id
			radio.Volume = S.radioVol / 100; radio.Looped = S.radioLoop
			radio:Play(); radioLbl.Text = "▶ " .. id
		end},
		{"pstop", function() radio:Stop(); radioLbl.Text = "■" end},
	})
	slider(c, "radioVol", 0, 100, function(v) return v .. "%" end, function(v) radio.Volume = v / 100 end)
	toggle(c, "radioLoop", function(v) radio.Looped = v end)
	radioLbl = label(c, "■", 13, "sub")
	blabel(c, "hintMusic", 12, "sub", nil, 30)
end

-- FLN 9: Performans + Sunucu + Bellek
local perfLbl, perfBars, memLbl, memBars
do
	local c = card(A[9])
	perfLbl = label(c, "", 13, "text", nil, "auto")
	perfBars = makeBars(c, 30, 50)
	btnRow(c, {{"miniPerf", function() openMini("perf") end}})
	local m = card(A[9])
	memLbl = label(m, "", 13, "text", nil, "auto")
	memBars = makeBars(m, 30, 50)
end

-- FLN 10: Modül sağlığı
local healthLbl
do
	local c = card(A[10])
	local eb = round(new("TextButton", {
		Text = "", Font = Enum.Font.GothamBold, TextSize = 15, TextColor3 = Color3.new(1, 1, 1),
		BackgroundColor3 = Color3.fromRGB(230, 40, 40), Size = UDim2.new(1, 0, 0, 40),
	}, c), 12, "btn")
	bind(eb, "emergency")
	eb.MouseButton1Click:Connect(function() stopAll(); notify(T("stopped"), true) end)
	healthLbl = label(c, "", 13, "text", nil, "auto")
end

-- FLN 12: Fling (teleport fling)
local flingList, flingTargetLbl, flingLbl, origPlat = nil, nil, nil, {}
function multiRun() return S.multiLoop or os.clock() < multiUntil end
function flingActive() return S.flingOn or os.clock() < burstUntil or multiRun() end
function flingPos(pl)
	local h = pl and pl.Character and pl.Character:FindFirstChild("HumanoidRootPart")
	return h and h.Position
end
function curTarget()
	if multiRun() then
		if #multiQueue == 0 then return nil end
		multiIdx = multiIdx % #multiQueue + 1
		return multiQueue[multiIdx]
	end
	return flingTarget
end
function flingBurst()
	if not flingTarget then notify(T("needTarget"), true) return end
	if S.flingMode == "vehicle" and not vehicle then notify(T("needBind"), true) return end
	burstUntil = os.clock() + S.flingDur / 10
	sfx("click")
end
function buildFlingList()
	if not flingList then return end
	for _, ch in ipairs(flingList:GetChildren()) do
		if ch:IsA("TextButton") then ch:Destroy() end
	end
	for _, pl in ipairs(Players:GetPlayers()) do
		if pl ~= lp then
			local b = round(new("TextButton", {
				Text = "", Font = Enum.Font.GothamMedium, TextSize = 12, TextXAlignment = Enum.TextXAlignment.Left,
				Size = UDim2.new(1, 0, 0, 30),
			}, flingList), 10, "btn")
			new("UIPadding", {PaddingLeft = UDim.new(0, 8)}, b)
			local function upd()
				local sel = flingTarget == pl
				b.Text = (sel and "◎  " or "○  ") .. pl.Name
				b.BackgroundColor3 = sel and C.acc or C.btn
				b.TextColor3 = sel and Color3.new(1, 1, 1) or C.text
			end
			reg(accReg, b, upd)
			choiceUpd[#choiceUpd + 1] = upd
			upd()
			b.MouseButton1Click:Connect(function()
				sfx("click")
				flingTarget = (flingTarget == pl) and nil or pl
				for _, f in ipairs(choiceUpd) do f() end
			end)
		end
	end
end
function flingTick()
	if not flingActive() then
		if origPlat.h then
			local h = hum()
			if h and h.Parent then h.PlatformStand = origPlat.p; h.AutoRotate = origPlat.a end
			origPlat = {}
		end
		return
	end
	if flingTarget and not flingTarget.Parent then flingTarget = nil end
	if S.flingMode ~= "char" then return end
	local me, h = myHRP(), hum()
	if not (me and h) then return end
	if not origPlat.h then origPlat = {h = true, p = h.PlatformStand, a = h.AutoRotate} end
	h.PlatformStand = true; h.AutoRotate = false
	local tp = flingPos(frameTarget) or me.Position
	local o = S.flingOffset
	me.CFrame = CFrame.new(tp + Vector3.new(rnd:NextNumber(-o, o), 0, rnd:NextNumber(-o, o)))
		* CFrame.Angles(rnd:NextNumber(-3, 3), rnd:NextNumber(-3, 3), rnd:NextNumber(-3, 3))
	local pw = S.flingPower * 1.5
	me.AssemblyLinearVelocity = Vector3.new(rnd:NextNumber(-pw, pw), rnd:NextNumber(pw * 0.2, pw * 0.8), rnd:NextNumber(-pw, pw))
	me.AssemblyAngularVelocity = Vector3.new(rnd:NextNumber(-pw, pw), rnd:NextNumber(-pw, pw), rnd:NextNumber(-pw, pw))
end
do
	local c = card(A[12])
	blabel(c, "flingHint", 12, "sub", nil, 62)
	flingTargetLbl = label(c, "", 13, "text", nil, 20)
	refreshers[#refreshers + 1] = function()
		flingTargetLbl.Text = T("flingTarget") .. ": " .. (flingTarget and flingTarget.Name or T("flingNone"))
	end
	btnRow(c, {{"refresh", buildFlingList}, {"flingClear", function() flingTarget = nil; refreshAll() end}})
	flingList = new("Frame", {Size = UDim2.new(1, 0, 0, 0), AutomaticSize = Enum.AutomaticSize.Y, BackgroundTransparency = 1}, c)
	new("UIListLayout", {Padding = UDim.new(0, 4)}, flingList)
	local m = card(A[12])
	blabel(m, "flingMode", 13, "sub")
	choiceRow(m, "flingMode", {{"vehicle", "fmVeh"}, {"char", "fmChar"}})
	toggle(m, "flingOn")
	slider(m, "flingPower", 100, 12000)
	slider(m, "flingDur", 1, 50, function(v) return (v / 10) .. " s" end)
	slider(m, "flingOffset", 0, 20, function(v) return v .. " st" end)
	btnRow(m, {{"flingGo", flingBurst}, {"stop", function() S.flingOn = false; burstUntil = 0; refreshAll() end}})
	btnRow(m, {{"toCar", function() if flingTarget then tpVeh(flingTarget) else notify(T("needTarget"), true) end end},
		{"toMe", function() if flingTarget then tpMe(flingTarget) else notify(T("needTarget"), true) end end}})
	local w = card(A[12])
	blabel(w, "flingHint2", 12, "sub", nil, 44)
	btnRow(w, {{"miniFling", function() openMini("fling") end}})
	flingLbl = label(w, "", 12, "sub", nil, "auto")
	refreshers[#refreshers + 1] = function()
		flingLbl.Text = T("flingState") .. ": " .. (flingActive() and T("active") or T("none")) .. "  •  " .. T(S.flingMode == "vehicle" and "fmVeh" or "fmChar")
	end
end

-- FLN 13: Çoklu fırlatma
local multiList, multiLbl = nil, nil
function buildMultiList()
	if not multiList then return end
	for _, ch in ipairs(multiList:GetChildren()) do
		if ch:IsA("TextButton") then ch:Destroy() end
	end
	for _, pl in ipairs(Players:GetPlayers()) do
		if pl ~= lp then
			local b = round(new("TextButton", {
				Text = "", Font = Enum.Font.GothamMedium, TextSize = 12, TextXAlignment = Enum.TextXAlignment.Left,
				Size = UDim2.new(1, 0, 0, 30),
			}, multiList), 10, "btn")
			new("UIPadding", {PaddingLeft = UDim.new(0, 8)}, b)
			local function upd()
				local sel = multiSel[pl]
				b.Text = (sel and "☑  " or "☐  ") .. pl.Name
				b.BackgroundColor3 = sel and C.acc or C.btn
				b.TextColor3 = sel and Color3.new(1, 1, 1) or C.text
			end
			reg(accReg, b, upd)
			choiceUpd[#choiceUpd + 1] = upd
			upd()
			b.MouseButton1Click:Connect(function()
				sfx("click")
				multiSel[pl] = (not multiSel[pl]) and true or nil
				for _, f in ipairs(choiceUpd) do f() end
			end)
		end
	end
end
function multiStart()
	multiQueue = {}
	for _, pl in ipairs(Players:GetPlayers()) do
		if pl ~= lp and multiSel[pl] then table.insert(multiQueue, pl) end
	end
	if #multiQueue == 0 then notify(T("needSel"), true) return end
	if S.flingMode == "vehicle" and not vehicle then notify(T("needBind"), true) return end
	multiIdx = 0
	multiUntil = os.clock() + S.multiDur / 10
	sfx("click")
end
do
	local c = card(A[13])
	blabel(c, "multiHint", 12, "sub", nil, 50)
	multiLbl = label(c, "", 13, "text", nil, 20)
	refreshers[#refreshers + 1] = function()
		multiLbl.Text = T("multiState") .. ": " .. #multiQueue .. "  •  " .. (multiRun() and T("active") or T("none"))
	end
	btnRow(c, {{"multiAll", function()
		for _, pl in ipairs(Players:GetPlayers()) do if pl ~= lp then multiSel[pl] = true end end
		for _, f in ipairs(choiceUpd) do f() end
	end}, {"multiClear", function()
		multiSel = {}; multiQueue = {}; multiUntil = 0
		refreshAll()
	end}})
	multiList = new("Frame", {Size = UDim2.new(1, 0, 0, 0), AutomaticSize = Enum.AutomaticSize.Y, BackgroundTransparency = 1}, c)
	new("UIListLayout", {Padding = UDim.new(0, 4)}, multiList)
	local m = card(A[13])
	btnRow(m, {{"multiGo", multiStart}})
	toggle(m, "multiLoop", function(v) if not v and #multiQueue > 0 then multiUntil = 0 end end)
	slider(m, "multiDur", 10, 100, function(v) return (v / 10) .. " s" end)
	slider(m, "flingPower", 100, 12000)
	btnRow(m, {{"stop", function() multiUntil = 0; S.multiLoop = false; refreshAll() end}})
end

-- FLN 14: ESP
local espRangeLbl
function clearEsp()
	for _, o in ipairs(espObjs) do if o.Parent then o:Destroy() end end
	espObjs = {}
end
function refreshEsp()
	clearEsp()
	if not S.esp then return end
	for _, pl in ipairs(Players:GetPlayers()) do
		if pl ~= lp then
			local ch = pl.Character
			local hrp = ch and ch:FindFirstChild("HumanoidRootPart")
			if hrp then
				local rows = 1 + (S.espDisplay and 1 or 0) + (S.espAge and 1 or 0)
				local bb = new("BillboardGui", {
					Name = "XEsp", Size = UDim2.fromOffset(220, rows * 17),
					StudsOffset = Vector3.new(0, 3.4, 0), AlwaysOnTop = true,
					MaxDistance = S.espRange, Adornee = hrp, LightInfluence = 0,
				}, hrp, true)
				espObjs[#espObjs + 1] = bb
				local fr = new("Frame", {Size = UDim2.fromScale(1, 1), BackgroundTransparency = 1}, bb, true)
				new("UIListLayout", {SortOrder = Enum.SortOrder.LayoutOrder, HorizontalAlignment = Enum.HorizontalAlignment.Center}, fr)
				local function txt(t, col, order)
					local l = new("TextLabel", {
						Text = t, Font = Enum.Font.GothamBold, TextSize = 13, TextColor3 = col,
						TextStrokeColor3 = Color3.new(0, 0, 0), TextStrokeTransparency = 0.25,
						BackgroundTransparency = 1, Size = UDim2.new(1, 0, 0, 17), LayoutOrder = order,
					}, fr, true)
					return l
				end
				txt(pl.Name, C.acc, 1)
				if S.espDisplay then txt(pl.DisplayName, Color3.fromRGB(235, 235, 240), 2) end
				if S.espAge then txt(T("pfAge") .. ": " .. pl.AccountAge, Color3.fromRGB(150, 220, 160), 3) end
			end
		end
	end
end
do
	local c = card(A[14])
	blabel(c, "espHint", 12, "sub", nil, 34)
	toggle(c, "esp", function() refreshEsp() end)
	toggle(c, "espDisplay", function() refreshEsp() end)
	toggle(c, "espAge", function() refreshEsp() end)
	espRangeLbl = label(c, "", 13, "text", nil, 20)
	refreshers[#refreshers + 1] = function() espRangeLbl.Text = T("espRange") .. ": " .. S.espRange end
	slider(c, "espRange", 100, 3000, nil, refreshEsp)
	btnRow(c, {{"espRefresh", refreshEsp}, {"stop", function() S.esp = false; clearEsp(); refreshAll() end}})
end

-- FLN 11: Ara
local searchIndex = {}
function idx(sec, tab, ...)
	for _, k in ipairs({...}) do searchIndex[#searchIndex + 1] = {k, sec, tab} end
end
idx(1, 1, "tMove", "fly", "speed", "noclip", "spin", "spinPower", "driveAssist", "miniQuick")
idx(1, 2, "tRoutes", "route12", "route34", "autoRoute", "dwell10", "orbit", "orbitR", "orbitS", "setStart", "goStart")
idx(1, 3, "tPlayers", "searchPlayer", "watch", "follow", "followDist", "radar", "range")
idx(1, 4, "tLook", "rgb", "rainbow", "colorAnim", "rgbSpeed", "neon", "glow", "fire", "aura", "auraL")
idx(1, 5, "tWorld", "timeOn", "clock10", "filterL", "weatherL", "wRain", "wSnow", "wFog", "wStorm", "lightning", "fNight")
idx(1, 6, "tGuard", "antifall", "proxAlarm", "shield", "proxDist", "proxEscape")
idx(1, 7, "tChar", "wsOn", "jpOn", "bodyH", "bodyW", "bodyHead")
idx(1, 8, "tMusic", "radioVol", "radioLoop")
idx(1, 9, "tPerf", "pFps", "pPing", "sPlayers", "sUptime", "mLua", "mTotal")
idx(1, 10, "tHealth", "emergency")
idx(1, 11, "tSearch")
idx(1, 12, "tFling", "flingOn", "flingMode", "flingPower", "flingDur", "flingOffset", "flingGo", "flingClear")
idx(1, 13, "tMulti", "multiGo", "multiLoop", "multiDur", "multiAll", "multiState")
idx(1, 14, "tEsp", "esp", "espRange", "espAge", "espDisplay", "espRefresh")
idx(2, 1, "nProfile", "socTitle", "pfName", "pfPremium")
idx(2, 2, "nNotes", "notesTitle", "recentTitle", "noteSave")
idx(2, 3, "nLog")
idx(3, 1, "cQuick"); idx(3, 2, "cTpl", "favTitle", "copyBox"); idx(3, 3, "cGen", "topicL", "nickL")
idx(4, 1, "sTheme", "accent", "bgcol", "menuRGB", "bgRGB", "style", "stGlass", "stNeon", "stGold")
idx(4, 2, "sScreen", "alphaP", "scaleP", "adaptive", "device", "restoreCorner", "center", "openAnim", "panels")
idx(4, 3, "sText", "lang", "fontLbl", "boldAll", "typeDelta", "lineH10")
idx(4, 4, "sSound", "mute", "volOpen", "volClick", "volErr", "volNote", "shape", "radiusP", "strokeT")
idx(4, 5, "sProfiles", "slot1", "slot2", "slot3", "export", "import", "autoSave")
idx(4, 6, "sAdv", "destroyAll", "closeMenu")

local sbox, sres
do
	local c = card(A[11])
	sbox = textbox(c, "searchPh", 34)
	sres = new("Frame", {Size = UDim2.new(1, 0, 0, 0), AutomaticSize = Enum.AutomaticSize.Y, BackgroundTransparency = 1}, c)
	new("UIListLayout", {Padding = UDim.new(0, 4)}, sres)
end
local secKeys = {"secFLN", "secNotes", "secChat", "secSet"}
function doSearch()
	for _, ch in ipairs(sres:GetChildren()) do
		if ch:IsA("GuiObject") then ch:Destroy() end
	end
	local q = sbox.Text:lower()
	if q == "" then return end
	local n = 0
	for _, e in ipairs(searchIndex) do
		local dd = D[e[1]]
		if dd and (string.find(dd[1]:lower(), q, 1, true) or string.find(dd[2]:lower(), q, 1, true)) then
			n += 1
			if n > 12 then break end
			local b = round(new("TextButton", {
				Text = "", Font = Enum.Font.GothamMedium, TextSize = 12, TextXAlignment = Enum.TextXAlignment.Left,
				Size = UDim2.new(1, 0, 0, 30),
			}, sres), 10, "btn")
			new("UIPadding", {PaddingLeft = UDim.new(0, 8)}, b)
			th(b, "BackgroundColor3", "btn"); th(b, "TextColor3", "text")
			local key, sec, tab = e[1], e[2], e[3]
			local function f() if b.Parent then b.Text = T(key) .. "  →  " .. T(secKeys[sec]) .. " / " .. T(sections[sec].keys[tab]) end end
			refreshers[#refreshers + 1] = f
			f()
			b.MouseButton1Click:Connect(function() sfx("click"); gotoTab(sec, tab) end)
		end
	end
	if n == 0 then bind(label(sres, "", 13, "sub"), "noRes") end
end
sbox:GetPropertyChangedSignal("Text"):Connect(doSearch)

-- NOTLAR 1: Profil + Sosyal sayaç
local profLbl, socLbl
do
	local c = card(N[1])
	local row = new("Frame", {Size = UDim2.new(1, 0, 0, 68), BackgroundTransparency = 1}, c)
	local av = round(new("ImageLabel", {
		Size = UDim2.fromOffset(62, 62), Position = UDim2.fromOffset(0, 3),
		Image = "rbxthumb://type=AvatarHeadShot&id=" .. lp.UserId .. "&w=150&h=150",
	}, row), 31, "sw")
	th(av, "BackgroundColor3", "btn")
	profLbl = new("TextLabel", {
		Text = "", Font = Enum.Font.GothamMedium, TextSize = 12, TextXAlignment = Enum.TextXAlignment.Left,
		TextYAlignment = Enum.TextYAlignment.Top, BackgroundTransparency = 1,
		Position = UDim2.fromOffset(72, 0), Size = UDim2.new(1, -72, 1, 0),
	}, row)
	th(profLbl, "TextColor3", "text")
	local s = card(N[1])
	blabel(s, "socTitle", 13, "text", Enum.Font.GothamBold)
	socLbl = label(s, "", 12, "text", nil, "auto")
end

-- NOTLAR 2: Oyuncu notları + Son görülenler
local selNote, noteBox, noteLbl, recentLbl, nlist
function buildNoteList()
	if not nlist then return end
	for _, ch in ipairs(nlist:GetChildren()) do
		if ch:IsA("TextButton") then ch:Destroy() end
	end
	for _, e in ipairs(recent) do
		local b = round(new("TextButton", {
			Text = e.name, Font = Enum.Font.GothamMedium, TextSize = 12, TextXAlignment = Enum.TextXAlignment.Left,
			Size = UDim2.new(1, 0, 0, 28),
		}, nlist), 10, "btn")
		new("UIPadding", {PaddingLeft = UDim.new(0, 8)}, b)
		th(b, "BackgroundColor3", "btn"); th(b, "TextColor3", "text")
		b.MouseButton1Click:Connect(function()
			sfx("click")
			selNote = e
			local n = DATA.notes[tostring(e.id)]
			noteBox.Text = n and n.t or ""
		end)
	end
end
do
	local c = card(N[2])
	blabel(c, "noteHint", 12, "sub", nil, 30)
	nlist = new("Frame", {Size = UDim2.new(1, 0, 0, 0), AutomaticSize = Enum.AutomaticSize.Y, BackgroundTransparency = 1}, c)
	new("UIListLayout", {Padding = UDim.new(0, 4)}, nlist)
	noteBox = textbox(c, nil, 70, true)
	btnRow(c, {
		{"noteSave", function()
			if not selNote then return end
			DATA.notes[tostring(selNote.id)] = {n = selNote.name, t = noteBox.Text}
			log("note " .. selNote.name); notify(T("noteSaved")); saveData()
		end},
		{"noteDel", function()
			if not selNote then return end
			DATA.notes[tostring(selNote.id)] = nil
			noteBox.Text = ""; saveData()
		end},
	})
	local n = card(N[2])
	blabel(n, "notesTitle", 13, "text", Enum.Font.GothamBold)
	noteLbl = label(n, "", 12, "text", nil, "auto")
	local r = card(N[2])
	blabel(r, "recentTitle", 13, "text", Enum.Font.GothamBold)
	recentLbl = label(r, "", 12, "text", nil, "auto")
end

-- NOTLAR 3: Etkileşim kaydı
local logLbl
do
	local c = card(N[3])
	logLbl = label(c, "", 12, "text", nil, "auto")
	btnRow(c, {{"clear", function() logs = {} end}})
end

-- CHAT 1: Hızlı mesajlar
do
	local c = card(Cc[1])
	for i = 1, 8 do
		local key = "qm" .. i
		local r = new("Frame", {Size = UDim2.new(1, 0, 0, 34), BackgroundTransparency = 1}, c)
		local l = new("TextLabel", {
			Text = "", Font = Enum.Font.GothamMedium, TextSize = 12, TextTruncate = Enum.TextTruncate.AtEnd,
			TextXAlignment = Enum.TextXAlignment.Left, BackgroundTransparency = 1, Size = UDim2.new(1, -190, 1, 0),
		}, r)
		th(l, "TextColor3", "text")
		bind(l, key)
		local acts = {
			{"send", function() sendChat(T(key)) end}, {"copy", function() copyText(T(key)) end},
			{"fav", function() table.insert(DATA.favs, T(key)); buildFavs(); saveData() end},
		}
		for n, df in ipairs(acts) do
			local b = round(new("TextButton", {
				Text = "", Font = Enum.Font.GothamMedium, TextSize = 11, Size = UDim2.fromOffset(58, 28),
				Position = UDim2.new(1, -(4 - n) * 62, 0.5, -14),
			}, r), 10, "btn")
			th(b, "BackgroundColor3", "btn"); th(b, "TextColor3", "text")
			bind(b, df[1])
			b.MouseButton1Click:Connect(function() sfx("click"); df[2]() end)
		end
	end
end

-- CHAT 2: Şablon + Favoriler + kopya kutusu
local favHolder, tplBox
function buildFavs()
	if not favHolder then return end
	for _, ch in ipairs(favHolder:GetChildren()) do
		if ch:IsA("Frame") then ch:Destroy() end
	end
	for i, text in ipairs(DATA.favs) do
		local r = new("Frame", {Size = UDim2.new(1, 0, 0, 34), BackgroundTransparency = 1}, favHolder)
		local l = new("TextLabel", {
			Text = text, Font = Enum.Font.GothamMedium, TextSize = 12, TextTruncate = Enum.TextTruncate.AtEnd,
			TextXAlignment = Enum.TextXAlignment.Left, BackgroundTransparency = 1, Size = UDim2.new(1, -190, 1, 0),
		}, r)
		th(l, "TextColor3", "text")
		local acts = {
			{"send", function() sendChat(text) end}, {"copy", function() copyText(text) end},
			{"unfav", function() table.remove(DATA.favs, i); buildFavs(); saveData() end},
		}
		for n, df in ipairs(acts) do
			local b = round(new("TextButton", {
				Text = "", Font = Enum.Font.GothamMedium, TextSize = 11, Size = UDim2.fromOffset(58, 28),
				Position = UDim2.new(1, -(4 - n) * 62, 0.5, -14),
			}, r), 10, "btn")
			th(b, "BackgroundColor3", "btn"); th(b, "TextColor3", "text")
			bind(b, df[1])
			b.MouseButton1Click:Connect(function() sfx("click"); df[2]() end)
		end
	end
end
do
	local c = card(Cc[2])
	tplBox = textbox(c, "tplPh", 64, true)
	btnRow(c, {
		{"send", function() if tplBox.Text ~= "" then sendChat(tplBox.Text) end end},
		{"copy", function() if tplBox.Text ~= "" then copyText(tplBox.Text) end end},
	})
	btnRow(c, {{"favAdd", function()
		if tplBox.Text ~= "" then table.insert(DATA.favs, tplBox.Text); buildFavs(); saveData() end
	end}})
	local f = card(Cc[2])
	blabel(f, "favTitle", 13, "text", Enum.Font.GothamBold)
	favHolder = new("Frame", {Size = UDim2.new(1, 0, 0, 0), AutomaticSize = Enum.AutomaticSize.Y, BackgroundTransparency = 1}, f)
	new("UIListLayout", {Padding = UDim.new(0, 4)}, favHolder)
	local cb = card(Cc[2])
	blabel(cb, "copyBox", 13, "text", Enum.Font.GothamBold)
	copyBox = textbox(cb, nil, 50, true)
end

-- CHAT 3: Üreticiler
do
	local c = card(Cc[3])
	blabel(c, "topicL", 13, "text", Enum.Font.GothamBold)
	local topicLbl = label(c, "", 13, "sub", nil, "auto")
	local curTopic = 1
	local function showTopic() topicLbl.Text = T("tp" .. curTopic) end
	refreshers[#refreshers + 1] = showTopic
	showTopic()
	btnRow(c, {
		{"newTopic", function() curTopic = rnd:NextInteger(1, 8); showTopic() end},
		{"send", function() sendChat(T("tp" .. curTopic)) end},
		{"copy", function() copyText(T("tp" .. curTopic)) end},
	})
	local n = card(Cc[3])
	blabel(n, "nickL", 13, "text", Enum.Font.GothamBold)
	local nickLbl = label(n, "", 15, "sub")
	local pre = {"Shadow", "Turbo", "Neon", "Cyber", "Ghost", "Rocket", "Drift", "Nova", "Blaze", "Frost"}
	local suf = {"Rider", "Fox", "Wolf", "Racer", "Pilot", "Storm", "Hawk", "Knight", "Viper", "Phantom"}
	local function newNick()
		nickLbl.Text = pre[rnd:NextInteger(1, #pre)] .. suf[rnd:NextInteger(1, #suf)] .. rnd:NextInteger(10, 99)
	end
	newNick()
	btnRow(n, {{"newNick", newNick}, {"copy", function() copyText(nickLbl.Text) end}})
end

-- AYARLAR 1: Renk & Stil
do
	local c = card(St[1])
	blabel(c, "colorsT", 15, "text", Enum.Font.GothamBold)
	swatchRow(c, "accent", PAL, function(col)
		S.accR, S.accG, S.accB = math.floor(col.R * 255 + 0.5), math.floor(col.G * 255 + 0.5), math.floor(col.B * 255 + 0.5)
		accBase = col
		refreshAll()
		if not S.menuRGB then setAccent(col) end
	end)
	toggle(c, "menuRGB", function(v) if not v then setAccent(accBase) end end)
	swatchRow(c, "bgcol", BGPAL, function(col)
		S.bgR, S.bgG, S.bgB = math.floor(col.R * 255 + 0.5), math.floor(col.G * 255 + 0.5), math.floor(col.B * 255 + 0.5)
		refreshAll()
		if not S.bgRGB then setBg(col) end
	end)
	toggle(c, "bgRGB", function(v) if not v then setBg(Color3.fromRGB(S.bgR, S.bgG, S.bgB)) end end)
	local function accCustom() accBase = Color3.fromRGB(S.accR, S.accG, S.accB); if not S.menuRGB then setAccent(accBase) end end
	local function bgCustom() if not S.bgRGB then setBg(Color3.fromRGB(S.bgR, S.bgG, S.bgB)) end end
	slider(c, "accR", 0, 255, nil, accCustom); slider(c, "accG", 0, 255, nil, accCustom); slider(c, "accB", 0, 255, nil, accCustom)
	slider(c, "bgR", 0, 255, nil, bgCustom); slider(c, "bgG", 0, 255, nil, bgCustom); slider(c, "bgB", 0, 255, nil, bgCustom)
	local s = card(St[1])
	blabel(s, "style", 15, "text", Enum.Font.GothamBold)
	choiceRow(s, "style", {{"flat", "stFlat"}, {"glass", "stGlass"}, {"neon", "stNeon"}, {"gold", "stGold"}}, applyStyle)
end

-- AYARLAR 2: Ekran
do
	local c = card(St[2])
	blabel(c, "screenT", 15, "text", Enum.Font.GothamBold)
	slider(c, "alphaP", 0, 70, function(v) return v .. "%" end, applyAlpha)
	slider(c, "scaleP", 50, 150, function(v) return v .. "%" end, applyScale)
	toggle(c, "adaptive", applyScale)
	blabel(c, "device", 14)
	choiceRow(c, "device", {{"auto", "devAuto"}, {"pc", "devPC"}, {"phone", "devPhone"}}, function() applyDevice(true) end)
	blabel(c, "restoreCorner", 14)
	choiceRow(c, "corner", {{"bl", "cBL"}, {"br", "cBR"}, {"tl", "cTL"}, {"tr", "cTR"}}, placeRestore)
	blabel(c, "openAnim", 14)
	choiceRow(c, "openAnim", {{"pop", "oaPop"}, {"slide", "oaSlide"}})
	btnRow(c, {{"center", bringBack}})
	blabel(c, "backHint", 12, "sub", nil, 32)
	local p = card(St[2])
	blabel(p, "panels", 15, "text", Enum.Font.GothamBold)
	btnRow(p, {{"miniQuick", function() openMini("quick") end}, {"miniRoutes", function() openMini("routes") end}})
	btnRow(p, {{"miniMon", function() openMini("mon") end}, {"miniPerf", function() openMini("perf") end}})
	btnRow(p, {{"miniFling", function() openMini("fling") end}})
end

-- AYARLAR 3: Dil & Yazı
do
	local c = card(St[3])
	blabel(c, "lang", 15, "text", Enum.Font.GothamBold)
	choiceRow(c, "lang", {{"tr", "Türkçe"}, {"en", "English"}}, function() relang() end)
	local t = card(St[3])
	blabel(t, "preview", 16, "text", nil, 24)
	blabel(t, "fontLbl", 14)
	local opts = {}
	for i, f in ipairs(FONTS) do opts[i] = {i, f[1]} end
	choiceRow(t, "fontIdx", opts, applyType)
	toggle(t, "boldAll", applyType)
	slider(t, "typeDelta", -3, 6, nil, applyType)
	slider(t, "lineH10", 8, 16, function(v) return v / 10 end, applyType)
end

-- AYARLAR 4: Ses & Şekil
do
	local c = card(St[4])
	toggle(c, "mute")
	for _, k in ipairs({"volOpen", "volClick", "volErr", "volNote"}) do
		slider(c, k, 0, 100, function(v) return v .. "%" end)
	end
	btnRow(c, {{"volOpen", function() sfx("open") end, " ▶"}, {"volClick", function() sfx("click") end, " ▶"}})
	btnRow(c, {{"volErr", function() sfx("err") end, " ▶"}, {"volNote", function() sfx("note") end, " ▶"}})
	local s = card(St[4])
	blabel(s, "shape", 15, "text", Enum.Font.GothamBold)
	choiceRow(s, "shape", {{"square", "shSquare"}, {"soft", "shSoft"}, {"pill", "shPill"}}, applyShape)
	slider(s, "radiusP", 0, 200, function(v) return v .. "%" end, applyShape)
	slider(s, "strokeT", 0, 4, nil, applyShape)
end

-- AYARLAR 5: Profiller
do
	local c = card(St[5])
	toggle(c, "autoSave")
	local sl = blabel(c, "saveOn", 12, "sub", nil, 18)
	if not canFile then bind(sl, "saveOff") end
	blabel(c, "hintSave", 12, "sub", nil, 30)
	for n = 1, 3 do
		btnRow(c, {
			{"slot" .. n, function() end},
			{"save", function() DATA.profiles[tostring(n)] = snapshot(); saveData(); notify(T("savedN")) end},
			{"load", function()
				local p = DATA.profiles[tostring(n)]
				if p then
					for _, k in ipairs(SAVE_KEYS) do
						if p[k] ~= nil and type(p[k]) == type(S[k]) then S[k] = p[k] end
					end
					applyAll()
				end
			end},
		})
	end
	local io = card(St[5])
	local box = textbox(io, nil, 70, true)
	btnRow(io, {
		{"export", function() box.Text = HttpService:JSONEncode(snapshot()) end},
		{"import", function()
			local ok, t = pcall(function() return HttpService:JSONDecode(box.Text) end)
			if ok and type(t) == "table" then
				for _, k in ipairs(SAVE_KEYS) do
					if t[k] ~= nil and type(t[k]) == type(S[k]) then S[k] = t[k] end
				end
				applyAll()
			end
		end},
	})
end

-- AYARLAR 6: Gelişmiş
do
	local c = card(St[6])
	blabel(c, "speedT", 15, "text", Enum.Font.GothamBold)
	slider(c, "speed", 10, 500); slider(c, "spinPower", 10, 10000)
	slider(c, "dwell10", 0, 30, function(v) return (v / 10) .. " s" end)
	slider(c, "rgbSpeed", 1, 10)
	local k = card(St[6])
	btnRow(k, {{"compact", function() setCompact(true) end}})
	btnRow(k, {{"closeMenu", closeMenu}})
	btnRow(k, {{"destroyAll", shutdown}})
end
-- >>> 2. PARÇA BİTTİ. 3. PARÇAYI HEMEN ALTINA YAPIŞTIR <<< -- ===== (3/3) Mini paneller =====
makeMini("quick", "miniQuick", 20, 80, function(f)
	toggle(f, "fly", function(v)
		pad.Visible = v
		if not v then for k in pairs(dirs) do dirs[k] = false end end
	end)
	toggle(f, "noclip"); toggle(f, "spin"); toggle(f, "fire"); toggle(f, "neon"); toggle(f, "rgb")
	slider(f, "speed", 10, 500)
	local eb = round(new("TextButton", {
		Text = "", Font = Enum.Font.GothamBold, TextSize = 14, TextColor3 = Color3.new(1, 1, 1),
		BackgroundColor3 = Color3.fromRGB(230, 40, 40), Size = UDim2.new(1, 0, 0, 34),
	}, f), 12, "btn")
	bind(eb, "emergency")
	eb.MouseButton1Click:Connect(function() stopAll(); notify(T("stopped"), true) end)
end)
makeMini("routes", "miniRoutes", 260, 80, function(f)
	btnRow(f, {{"save", function() savePoint(1) end, " 1"}, {"save", function() savePoint(2) end, " 2"}})
	btnRow(f, {{"save", function() savePoint(3) end, " 3"}, {"save", function() savePoint(4) end, " 4"}})
	toggle(f, "autoAB", function(v)
		if v then autoCheck() elseif job and job.route == "autoAB" then job = nil end
	end, "route12")
	toggle(f, "autoCD", function(v)
		if v then autoCheck() elseif job and job.route == "autoCD" then job = nil end
	end, "route34")
	btnRow(f, {{"stop", function() job = nil end}})
	slider(f, "speed", 10, 500)
end)
makeMini("mon", "miniMon", 20, 220, function(f) miniLbls.mon = label(f, "", 13, "text", nil, "auto") end)
makeMini("perf", "miniPerf", 260, 220, function(f) miniLbls.perf = label(f, "", 13, "text", nil, "auto") end)
makeMini("fling", "miniFling", 500, 80, function(f)
	miniLbls.fling = label(f, "", 12, "sub", nil, "auto")
	refreshers[#refreshers + 1] = function()
		miniLbls.fling.Text = T("flingTarget") .. ": " .. (flingTarget and flingTarget.Name or T("flingNone"))
	end
	toggle(f, "flingOn")
	slider(f, "flingPower", 100, 12000)
	btnRow(f, {{"flingGo", flingBurst}, {"stop", function() S.flingOn = false; burstUntil = 0; refreshAll() end}})
end)

-- ===== Header butonları =====
hbtn("×", 34, closeMenu)
hbtn("–", 64, function() setCompact(true) end)
hbtn("■", 94, function() stopAll(); notify(T("stopped"), true) end, true)
hbtn("🔍", 124, function() gotoTab(1, 11); sbox:CaptureFocus() end)
pillStop.MouseButton1Click:Connect(function() stopAll(); notify(T("stopped"), true) end)

-- ===== Canlı bilgiler =====
local pingCache, lastPing = nil, 0
function getPing()
	if os.clock() - lastPing > 1 then
		lastPing = os.clock()
		local ok, v = pcall(function() return Stats.Network.ServerStatsItem["Data Ping"]:GetValue() end)
		pingCache = ok and v or nil
	end
	return pingCache
end
function activeNames()
	local t = {}
	for _, k in ipairs(FEATURES) do if S[k] then t[#t + 1] = T(k) end end
	if job then t[#t + 1] = T("route") end
	return t
end
function monText()
	if not (vehicle and mainPart) then return T("noVeh") end
	local piv = vehicle:GetPivot()
	local rx, _, rz = piv:ToOrientation()
	return table.concat({
		T("mSpeed") .. string.format(": %.0f st/s", mainPart.AssemblyLinearVelocity.Magnitude),
		T("mHeight") .. string.format(": %.1f", piv.Position.Y),
		T("mParts") .. string.format(": %d / %d", #parts, initParts),
		T("mMass") .. string.format(": %.0f", mainPart.AssemblyMass),
		T("mTilt") .. string.format(": %.0f° / %.0f°", math.deg(rx), math.deg(rz)),
		T("mGround") .. ": " .. (grounded() and T("ground") or T("air")),
	}, "\n")
end
function perfText()
	local mn, mx, sum = 1e9, 0, 0
	for _, v in ipairs(fpsHist) do mn = math.min(mn, v); mx = math.max(mx, v); sum += v end
	local avg = #fpsHist > 0 and sum / #fpsHist or fps
	if #fpsHist == 0 then mn, mx = fps, fps end
	local ping = getPing()
	local state = fps >= 50 and T("good") or (fps >= 30 and T("mid") or T("bad"))
	return table.concat({
		T("pFps") .. string.format(": %d", fps),
		T("pMin") .. " / " .. T("pAvg") .. " / " .. T("pMax") .. string.format(": %.0f / %.0f / %.0f", mn, avg, mx),
		T("pPing") .. (ping and string.format(": %.0f ms", ping) or ": -"),
		T("sPlayers") .. string.format(": %d / %d", #Players:GetPlayers(), Players.MaxPlayers),
		T("sUptime") .. ": " .. fmtT(workspace.DistributedGameTime),
		T("pState") .. ": " .. state,
	}, "\n")
end
local uiCount, lastCount = 0, 0
function memText()
	local lua = collectgarbage("count") / 1024
	local total = 0
	pcall(function() total = Stats:GetTotalMemoryUsageMb() end)
	if os.clock() - lastCount > 1 then lastCount = os.clock(); uiCount = #gui:GetDescendants() end
	return table.concat({
		T("mLua") .. string.format(": %.1f MB", lua),
		T("mTotal") .. string.format(": %.0f MB", total),
		T("mUI") .. ": " .. uiCount,
		T("mReg") .. string.format(": %d / %d / %d", #texts, #themeReg + #accReg, #corners),
	}, "\n")
end
local checks = {
	neon = function() return vehicle ~= nil and next(origMat) ~= nil end,
	glow = function() return glowPart ~= nil end, fire = function() return #fires > 0 end,
	aura = function() return auraHL ~= nil end, antifall = function() return vehicle ~= nil and safeCF ~= nil end,
	radar = function() return myHRP() ~= nil end, proxAlarm = function() return vehicle ~= nil end,
	shield = function() return vehicle ~= nil end,
	timeOn = function() return true end, lightning = function() return true end,
	wsOn = function() return hum() ~= nil end, jpOn = function() return hum() ~= nil end,
	followOn = function() return followTarget ~= nil end,
	flingOn = function() return flingTarget ~= nil or vehicle ~= nil end,
	multiLoop = function() return #multiQueue > 0 end,
	esp = function() return #espObjs > 0 end,
}
function healthText()
	local lines = {}
	local function add(ok, name, extra) lines[#lines + 1] = (ok and "✔ " or "✖ ") .. name .. (extra and ("  " .. extra) or "") end
	add(vehicle ~= nil, T("hVeh"), vehicle and vehicle.Name or nil)
	for _, k in ipairs(FEATURES) do
		if S[k] then add((checks[k] or function() return vehicle ~= nil end)(), T(k)) else lines[#lines + 1] = "○ " .. T(k) end
	end
	lines[#lines + 1] = (job and "✔ " or "○ ") .. T("route")
	add(chatHooked, T("hChat"))
	local snd = true
	for _, s in pairs(sounds) do if not s.IsLoaded then snd = false end end
	add(snd, T("hSnd"))
	local names = activeNames()
	lines[#lines + 1] = T("active") .. ": " .. (#names > 0 and table.concat(names, ", ") or T("none"))
	return table.concat(lines, "\n")
end

local lastScan, seatBusy = 0, false
function scanSeats()
	if seatBusy then return end
	seatBusy = true
	task.spawn(function()
		local out, n = {}, 0
		for _, dsc in ipairs(workspace:GetDescendants()) do
			n += 1
			if n % 4000 == 0 then task.wait() end
			if dsc:IsA("VehicleSeat") then out[#out + 1] = dsc end
		end
		seatCache = out
		seatBusy = false
	end)
end
function radarTick()
	if not S.radar then
		for _, dt in ipairs(dots) do dt.Visible = false end
		radarTxt.Text = ""
		return
	end
	local now = os.clock()
	if now - lastScan > 8 then lastScan = now; scanSeats() end
	local me = myHRP()
	if not me then return end
	local myPos = me.Position
	local look = cam.CFrame.LookVector
	local flat = Vector3.new(look.X, 0, look.Z)
	if flat.Magnitude < 0.05 then flat = Vector3.new(0, 0, -1) end
	local ref = CFrame.lookAt(myPos, myPos + flat)
	local list = {}
	for _, pl in ipairs(Players:GetPlayers()) do
		if pl ~= lp then
			local h = pl.Character and pl.Character:FindFirstChild("HumanoidRootPart")
			if h then list[#list + 1] = {n = pl.Name, p = h.Position, k = "P"} end
		end
	end
	for _, s in ipairs(seatCache) do
		if s.Parent and not (vehicle and s:IsDescendantOf(vehicle)) then
			local m = rootModel(s)
			list[#list + 1] = {n = m and m.Name or s.Name, p = s.Position, k = "V"}
		end
	end
	for _, e in ipairs(list) do e.d = (e.p - myPos).Magnitude end
	table.sort(list, function(a, b) return a.d < b.d end)
	local di, lines = 0, {}
	for _, e in ipairs(list) do
		if e.d <= S.range then
			di += 1
			local dot = dots[di]
			if dot then
				local rel = ref:PointToObjectSpace(e.p)
				dot.Position = UDim2.fromOffset(80 + math.clamp(rel.X / S.range, -1, 1) * 72 - 3, 80 + math.clamp(rel.Z / S.range, -1, 1) * 72 - 3)
				dot.BackgroundColor3 = e.k == "P" and Color3.fromRGB(255, 60, 60) or Color3.fromRGB(255, 220, 0)
				dot.Visible = true
			end
			if #lines < 6 then lines[#lines + 1] = string.format("[%s] %s  %.0fm", e.k, e.n, e.d) end
		end
	end
	for i = di + 1, #dots do dots[i].Visible = false end
	radarTxt.Text = table.concat(lines, "\n")
end

function vis(sec, i) return win.Visible and sec.frame.Visible and sec.pages[i].Visible end
local alarmAt, lastEscape, lastRecent, lastChar, lastEsp = {}, 0, 0, 0, 0
function uiTick()
	local now = os.clock()
	local names = activeNames()
	local ping = getPing()
	hdrInfo.Text = string.format("%d FPS  •  %s  •  %s ms  •  %d", fps, clock(), ping and string.format("%.0f", ping) or "-", #names)
	pillTxt.Text = string.format("%d FPS • %s • %d", fps, clock(), #names)

	local myP = vehicle and mainPart and mainPart.Position
	for _, pl in ipairs(Players:GetPlayers()) do
		if pl ~= lp then
			local h = pl.Character and pl.Character:FindFirstChild("HumanoidRootPart")
			if h then
				local hm = pl.Character:FindFirstChildOfClass("Humanoid")
				local inMine = hm and hm.SeatPart and vehicle and hm.SeatPart:IsDescendantOf(vehicle)
				if myP and not inMine then
					local dist = (h.Position - myP).Magnitude
					if S.proxAlarm and dist <= S.proxDist and now - (alarmAt[pl] or 0) > 3 then
						alarmAt[pl] = now
						notify(T("proxMsg") .. ": " .. pl.Name .. string.format(" (%.0fm)", dist), true)
						log("near " .. pl.Name)
						if S.proxEscape and now - lastEscape > 10 and points[0] and not job then
							lastEscape = now; go({0}, false)
						end
					end
				end
			end
		end
	end
	if now - lastRecent > 2 then
		lastRecent = now
		local me = myHRP()
		if me then
			for _, pl in ipairs(Players:GetPlayers()) do
				local h = pl ~= lp and pl.Character and pl.Character:FindFirstChild("HumanoidRootPart")
				if h and (h.Position - me.Position).Magnitude < 80 then seenPlayer(pl) end
			end
		end
	end
	if S.esp and now - lastEsp > 1 then lastEsp = now; refreshEsp() end
	if S.timeOn then Lighting.ClockTime = S.clock10 / 10 end
	if (S.lightning or S.weather == "storm") and now > nextBolt then nextBolt = now + rnd:NextNumber(3, 9); bolt() end
	if (S.wsOn or S.jpOn) and now - lastChar > 0.3 then lastChar = now; applyChar() end

	if vis(FLN, 3) then radarTick() end
	if vis(FLN, 6) then monLbl.Text = monText() end
	if minis.mon and minis.mon.Visible then miniLbls.mon.Text = monText() end
	if vis(FLN, 9) then
		perfLbl.Text = perfText(); setBars(perfBars, fpsHist, 120, 50)
		memLbl.Text = memText(); setBars(memBars, memHist, math.max(1, (memHist[#memHist] or 1) * 1.5), 50)
	end
	if minis.perf and minis.perf.Visible then miniLbls.perf.Text = perfText() end
	if vis(FLN, 10) then healthLbl.Text = healthText() end
	if vis(NOT, 1) then
		profLbl.Text = table.concat({
			T("pfName") .. ": " .. lp.Name, T("pfDisplay") .. ": " .. lp.DisplayName, "ID: " .. lp.UserId,
			T("pfAge") .. ": " .. lp.AccountAge,
			T("pfPremium") .. ": " .. (lp.MembershipType == Enum.MembershipType.Premium and T("yes") or T("no")),
			T("pfSession") .. ": " .. fmtT(now - startT),
		}, "\n")
		local lines = {}
		for _, pl in ipairs(Players:GetPlayers()) do
			if pl ~= lp and seenAt[pl.UserId] then
				lines[#lines + 1] = pl.Name .. "  " .. fmtT(now - math.max(seenAt[pl.UserId], startT))
			end
		end
		socLbl.Text = #lines > 0 and table.concat(lines, "\n", 1, math.min(#lines, 10)) or T("none")
	end
	if vis(NOT, 2) then
		local nl = {}
		for _, e in pairs(DATA.notes) do nl[#nl + 1] = (e.n or "?") .. ": " .. (e.t or "") end
		noteLbl.Text = #nl > 0 and table.concat(nl, "\n") or T("none")
		local rl = {}
		for i, e in ipairs(recent) do
			if i > 8 then break end
			rl[#rl + 1] = e.name .. "  " .. fmtT(now - e.t) .. " " .. T("ago")
		end
		recentLbl.Text = #rl > 0 and table.concat(rl, "\n") or T("none")
	end
	if vis(NOT, 3) then logLbl.Text = #logs > 0 and table.concat(logs, "\n", 1, math.min(#logs, 15)) or T("logEmpty") end
end

-- ===== Görsel efektler =====
function visual()
	local t = os.clock()
	local doPaint = S.rainbow or S.rgb or S.colorAnim
	if doPaint or S.neon then
		local piv = vehicle:GetPivot()
		local base = (t * S.rgbSpeed * 0.1) % 1
		local mix = (math.sin(t * S.rgbSpeed * 0.6) + 1) / 2
		for _, p in ipairs(parts) do
			if p.Transparency < 0.95 then
				if doPaint then
					if not origColor[p] then origColor[p] = p.Color end
					if S.rainbow then
						local rel = piv:PointToObjectSpace(p.Position)
						p.Color = Color3.fromHSV((base + (rel.Z + rel.X) * 0.03) % 1, 1, 1)
					elseif S.rgb then
						p.Color = Color3.fromHSV(base, 1, 1)
					else
						p.Color = colA:Lerp(colB, mix)
					end
				end
				if S.neon then
					if not origMat[p] then origMat[p] = p.Material end
					p.Material = Enum.Material.Neon
				end
			end
		end
	end
	if S.glow and mainPart and mainPart.Parent then
		if not glowPart or not glowPart.Parent then
			glowPart = Instance.new("Part")
			glowPart.Name = "XGlow"
			glowPart.Size = Vector3.new(2, 0.2, 2)
			glowPart.Transparency = 1
			glowPart.CanCollide = false; glowPart.CanQuery = false; glowPart.CanTouch = false
			glowPart.Massless = true
			glowPart.CFrame = mainPart.CFrame * CFrame.new(0, -(mainPart.Size.Y / 2 + 1), 0)
			local w = Instance.new("WeldConstraint")
			w.Part0 = glowPart; w.Part1 = mainPart; w.Parent = glowPart
			glowLight = Instance.new("PointLight")
			glowLight.Range = 26; glowLight.Parent = glowPart
			glowPart.Parent = workspace
		end
		glowLight.Brightness = S.glowB
		glowLight.Color = Color3.fromHSV((t * 0.2) % 1, 1, 1)
	elseif glowPart then
		killGlow()
	end
end

-- ===== Döngüler =====
on(RunService.RenderStepped, (function()
	local frames, tAcc, hAcc = 0, 0, 0
	return function(dt)
		frames += 1; tAcc += dt; hAcc += dt
		if tAcc >= 0.5 then fps = math.floor(frames / tAcc + 0.5); frames, tAcc = 0, 0 end
		if hAcc >= 0.5 then
			hAcc = 0
			fpsHist[#fpsHist + 1] = fps
			if #fpsHist > 30 then table.remove(fpsHist, 1) end
		end
		if rainEm.Enabled or snowEm.Enabled then
			if not wxPart.Parent then wxPart.Parent = workspace.CurrentCamera end
			wxPart.CFrame = CFrame.new(cam.CFrame.Position + Vector3.new(0, 40, 0))
		end
	end
end)())

on(RunService.Stepped, function()
	if not vehicle then return end
	if flingActive() then
		if next(originals) then restoreCollide() end
	elseif S.noclip or job or S.spin then
		for _, p in ipairs(parts) do
			if p.CanCollide then originals[p] = true; p.CanCollide = false end
		end
	elseif next(originals) then
		restoreCollide()
	end
end)

local acc, pt, lastSafe, lastAF, lastBg, lastMem, lastSave, lastShield = 0, 0, 0, 0, 0, 0, 0, 0
on(RunService.Heartbeat, function(dt)
	detect()
	local now = os.clock()
	if S.menuRGB then setAccent(Color3.fromHSV((now * 0.15) % 1, 0.85, 1)) end
	if S.bgRGB and now - lastBg > 0.1 then lastBg = now; setBg(Color3.fromHSV((now * 0.04) % 1, 0.55, 0.22)) end
	if auraHL and S.auraType == "rainbow" then
		local c = Color3.fromHSV((now * 0.3) % 1, 1, 1)
		auraHL.FillColor = c; auraHL.OutlineColor = c
	end
	if now - lastMem > 1 then
		lastMem = now
		memHist[#memHist + 1] = collectgarbage("count") / 1024
		if #memHist > 30 then table.remove(memHist, 1) end
	end
	if now - lastSave > 5 then lastSave = now; saveData() end
	pt += dt
	if pt > 1 then pt = 0; refreshParts() end
	acc += dt
	if acc > 0.15 then acc = 0; uiTick() end
	frameTarget = flingActive() and curTarget() or nil
	flingTick()
	if not vehicle then return end

	visual()

	-- Kalkan: biri çok yakınken aracın kendi fiziğini dondurur (başkasını etkilemez)
	if S.shield and mainPart and not (S.fly or S.orbit or job or flingActive() or (S.followOn and followTarget)) and now - lastShield > 0.03 then
		lastShield = now
		local threat = false
		for _, pl in ipairs(Players:GetPlayers()) do
			if pl ~= lp then
				local h = pl.Character and pl.Character:FindFirstChild("HumanoidRootPart")
				if h and (h.Position - mainPart.Position).Magnitude <= S.proxDist then threat = true; break end
			end
		end
		if threat then
			vehicle:PivotTo(vehicle:GetPivot())
			for _, p in ipairs(parts) do
				p.AssemblyLinearVelocity = Vector3.zero
				p.AssemblyAngularVelocity = Vector3.zero
			end
		end
	end

	if S.antifall and mainPart and not flingActive() then
		if now - lastAF > 0.1 then
			lastAF = now
			local vy = mainPart.AssemblyLinearVelocity.Y
			if grounded() and now - lastSafe > 0.5 then lastSafe = now; safeCF = vehicle:GetPivot() end
			local deep = safeCF and mainPart.Position.Y < safeCF.Position.Y - 150
			if safeCF and not (S.fly or S.orbit or job) and ((vy < -70 and not groundWithin(50)) or deep) then
				resetTo(safeCF + Vector3.new(0, 4, 0))
				notify(T("antiMsg"), true)
			end
		end
	end

	if not S.orbit then orb.on = false end
	local flyIn = dirs.f or dirs.b or dirs.l or dirs.r or dirs.u or dirs.d
	local following = S.followOn and followTarget ~= nil
	local doSpin = S.spin
	local flinging = flingActive() and S.flingMode == "vehicle" and mainPart ~= nil
	if not (S.fly or doSpin or S.orbit or job or following or flinging) then hold = nil return end
	if S.driveAssist and seated and not job and not S.orbit and not following and not flyIn and not flinging and driving() then
		hold = nil
		return
	end

	hold = hold or vehicle:GetPivot()
	local pos, rot = hold.Position, hold.Rotation

	if job then
		if os.clock() >= job.wait then
			local tp = points[job.list[job.i]]
			if not tp then
				job = nil
			else
				local diff = tp - pos
				local step = S.speed * dt
				if diff.Magnitude <= step then
					pos = tp
					if job.loop then
						job.i = job.i % #job.list + 1
						job.wait = os.clock() + S.dwell10 / 10
					else
						job = nil
					end
				else
					pos += diff.Unit * step
				end
			end
		end
	elseif S.orbit then
		if not orb.on then
			orb.on = true
			if not orb.center then
				orb.center = pos + Vector3.new(S.orbitR, 0, 0)
				orb.theta = math.pi
			else
				orb.theta = math.atan2(pos.Z - orb.center.Z, pos.X - orb.center.X)
			end
			orb.h = pos.Y
		end
		local w = S.orbitS / 10
		orb.theta += w * dt
		pos = Vector3.new(orb.center.X + math.cos(orb.theta) * S.orbitR, orb.h, orb.center.Z + math.sin(orb.theta) * S.orbitR)
		rot = CFrame.Angles(0, -w * dt, 0) * rot
	elseif following then
		local h = followTarget.Character and followTarget.Character:FindFirstChild("HumanoidRootPart")
		if h then
			local away = Vector3.new(pos.X - h.Position.X, 0, pos.Z - h.Position.Z)
			if away.Magnitude < 1 then away = Vector3.new(0, 0, 1) end
			local goal = h.Position + away.Unit * S.followDist + Vector3.new(0, 4, 0)
			local diff = goal - pos
			local step = S.speed * dt
			if diff.Magnitude > step then pos += diff.Unit * step else pos = goal end
		else
			S.followOn = false; followTarget = nil
		end
	elseif S.fly then
		local cf = cam.CFrame
		local fwd = Vector3.new(cf.LookVector.X, 0, cf.LookVector.Z)
		local rgt = Vector3.new(cf.RightVector.X, 0, cf.RightVector.Z)
		fwd = fwd.Magnitude > 0.01 and fwd.Unit or Vector3.zero
		rgt = rgt.Magnitude > 0.01 and rgt.Unit or Vector3.zero
		local v = Vector3.zero
		if dirs.f then v += fwd end
		if dirs.b then v -= fwd end
		if dirs.r then v += rgt end
		if dirs.l then v -= rgt end
		if dirs.u then v += Vector3.yAxis end
		if dirs.d then v -= Vector3.yAxis end
		if v.Magnitude > 0 then pos += v.Unit * S.speed * dt end
	elseif flinging then
		local o = S.flingOffset
		local tp = flingPos(frameTarget)
		if tp then
			pos = tp
			if o > 0 then pos += Vector3.new(rnd:NextNumber(-o, o), 0, rnd:NextNumber(-o, o)) end
		elseif o > 0 then
			pos += Vector3.new(rnd:NextNumber(-o, o), 0, rnd:NextNumber(-o, o))
		end
		rot = CFrame.Angles(rnd:NextNumber(-3, 3), rnd:NextNumber(-3, 3), rnd:NextNumber(-3, 3))
	end

	local newCF = CFrame.new(pos) * rot
	if doSpin then newCF = newCF * CFrame.Angles(0, (S.spinPower / 10) * dt, 0) end
	hold = newCF
	vehicle:PivotTo(newCF)
	for _, p in ipairs(parts) do
		p.AssemblyLinearVelocity = Vector3.zero
		p.AssemblyAngularVelocity = Vector3.zero
	end
	if flinging then
		local pw = S.flingPower
		for _, p in ipairs(parts) do
			p.AssemblyLinearVelocity = Vector3.new(rnd:NextNumber(-pw, pw), rnd:NextNumber(pw * 0.2, pw * 0.8), rnd:NextNumber(-pw, pw))
			p.AssemblyAngularVelocity = Vector3.new(rnd:NextNumber(-pw, pw), rnd:NextNumber(-pw, pw), rnd:NextNumber(-pw, pw))
		end
	end
end)

on(Players.PlayerAdded, function(pl)
	seenPlayer(pl)
	on(pl.CharacterAdded, function() task.delay(0.6, refreshEsp) end)
	task.delay(0.5, function() buildPlayers(); buildNoteList(); buildFlingList(); buildMultiList(); refreshEsp() end)
end)
on(Players.PlayerRemoving, function(pl)
	if flingTarget == pl then flingTarget = nil end
	multiSel[pl] = nil
	for i = #multiQueue, 1, -1 do
		if multiQueue[i] == pl then table.remove(multiQueue, i) end
	end
	task.delay(0.2, function() buildPlayers(); buildFlingList(); buildMultiList(); refreshEsp() end)
end)
on(cam:GetPropertyChangedSignal("ViewportSize"), applyScale)

-- ===== /back komutu + RightShift =====
function chatCmd(txt)
	if txt and txt:lower():match("^%s*/back%s*$") then bringBack() end
end
pcall(function() on(lp.Chatted, chatCmd); chatHooked = true end)
pcall(function()
	local tcs = game:GetService("TextChatService")
	on(tcs.SendingMessage, function(m) chatCmd(m.Text) end)
	chatHooked = true
end)
on(UIS.InputBegan, function(i, gp)
	if gp or i.KeyCode ~= Enum.KeyCode.RightShift then return end
	if win.Visible then setCompact(true) elseif pill.Visible then setCompact(false) else bringBack() end
end)

-- ===== Başlangıç =====
selectTab(1, 1); selectTab(2, 1); selectTab(3, 1); selectTab(4, 1)
showSection(1)
applyDevice(true)
applyAll()
buildPlayers(); buildNoteList(); buildFavs(); buildFlingList(); buildMultiList()

-- ===== Giriş: Matrix + X (büyüyerek) + altın zincir (parlamalı) + Allah is watching you =====
task.spawn(function()
	local skip = false
	local function waitS(t)
		local t0 = os.clock()
		while os.clock() - t0 < t and not skip do task.wait() end
	end
	local layer = new("CanvasGroup", {
		Size = UDim2.fromScale(1, 1), BackgroundColor3 = Color3.new(0, 0, 0), BackgroundTransparency = 0.2,
		BorderSizePixel = 0, ZIndex = 50,
	}, gui, true)
	local skipBtn = new("TextButton", {Text = "", BackgroundTransparency = 1, Size = UDim2.fromScale(1, 1), ZIndex = 90}, layer, true)
	skipBtn.MouseButton1Click:Connect(function() skip = true end)

	for i = 1, 90 do
		local left = i % 2 == 0
		local xs = left and rnd:NextNumber(0, 0.3) or rnd:NextNumber(0.7, 0.98)
		local n = rnd:NextInteger(9, 15)
		local chars = {}
		for k = 1, n do chars[k] = tostring(rnd:NextInteger(0, 1)) end
		chars[n] = '<font color="#FFFFFF">' .. chars[n] .. "</font>"
		local l = new("TextLabel", {
			Text = table.concat(chars, "\n"), RichText = true, Font = Enum.Font.Code, TextSize = 18, LineHeight = 1,
			TextColor3 = Color3.fromRGB(0, 255, 120), TextStrokeColor3 = Color3.fromRGB(0, 255, 120), TextStrokeTransparency = 0.55,
			BackgroundTransparency = 1, TextYAlignment = Enum.TextYAlignment.Top, ZIndex = 51,
			Size = UDim2.fromOffset(18, n * 18), Position = UDim2.new(xs, 0, 0, -n * 18),
		}, layer, true)
		new("UIGradient", {
			Rotation = 90,
			Transparency = NumberSequence.new({NumberSequenceKeypoint.new(0, 1), NumberSequenceKeypoint.new(1, 0)}),
		}, l, true)
		task.delay(rnd:NextNumber(0, 6), function()
			TweenService:Create(l, TweenInfo.new(rnd:NextNumber(1.5, 2.4), Enum.EasingStyle.Linear), {
				Position = UDim2.new(xs, 0, 1, 6),
			}):Play()
		end)
	end

	local xl = new("TextLabel", {
		Text = "X", Font = Enum.Font.GothamBlack, TextSize = 110, TextColor3 = Color3.fromRGB(255, 30, 30),
		TextStrokeColor3 = Color3.fromRGB(255, 0, 0), TextStrokeTransparency = 0.5, TextTransparency = 1,
		BackgroundTransparency = 1, AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromScale(0.5, 0.42),
		Size = UDim2.fromOffset(300, 130), ZIndex = 60,
	}, layer, true)
	local xlScale = new("UIScale", {Scale = 1.6}, xl, true)
	local byl = new("TextLabel", {
		Text = "by Rip_deathiscoming", Font = Enum.Font.GothamBold, TextSize = 24, TextColor3 = Color3.new(1, 1, 1),
		TextTransparency = 1, BackgroundTransparency = 1, AnchorPoint = Vector2.new(0.5, 0.5),
		Position = UDim2.fromScale(0.5, 0.62), Size = UDim2.fromOffset(300, 30), ZIndex = 60,
	}, layer, true)
	local byGrad = new("UIGradient", {
		Offset = Vector2.new(-1, 0),
		Color = ColorSequence.new({
			ColorSequenceKeypoint.new(0, Color3.fromRGB(255, 235, 130)), ColorSequenceKeypoint.new(0.5, Color3.fromRGB(255, 250, 210)),
			ColorSequenceKeypoint.new(1, Color3.fromRGB(230, 160, 30)),
		}),
	}, byl, true)
	local aw = new("TextLabel", {
		Text = '<font color="#FF3B3B">Allah</font> <font color="#FFD93B">is</font> <font color="#3BFF7A">watching</font> <font color="#3BA7FF">you</font>',
		RichText = true, Font = Enum.Font.GothamBold, TextSize = 40, TextTransparency = 1, BackgroundTransparency = 1,
		AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromScale(0.5, 0.5), Size = UDim2.fromOffset(720, 60), ZIndex = 60,
	}, layer, true)

	local chainGrp = new("CanvasGroup", {Size = UDim2.fromScale(1, 1), BackgroundTransparency = 1, ZIndex = 62}, layer, true)
	for _, side in ipairs({-1, 1}) do
		for k = 0, 8 do
			local oval = (k % 2 == 0)
			local link = new("Frame", {
				Size = UDim2.fromOffset(oval and 28 or 12, oval and 14 or 10), AnchorPoint = Vector2.new(0.5, 0.5),
				BackgroundColor3 = Color3.fromRGB(255, 200, 40), BackgroundTransparency = oval and 1 or 0, BorderSizePixel = 0,
				ZIndex = 62, Position = UDim2.new(0.5, side * (1100 + k * 26), 0.62, 2),
			}, chainGrp, true)
			new("UICorner", {CornerRadius = UDim.new(0.5, 0)}, link, true)
			if oval then
				local st = new("UIStroke", {Color = Color3.fromRGB(255, 205, 50), Thickness = 3}, link, true)
				new("UIGradient", {Color = ColorSequence.new(Color3.fromRGB(255, 235, 120), Color3.fromRGB(220, 150, 20))}, st, true)
			end
			task.delay(0.6 + k * 0.07, function()
				TweenService:Create(link, TweenInfo.new(1.1, Enum.EasingStyle.Quad, Enum.EasingDirection.Out), {
					Position = UDim2.new(0.5, side * (150 + k * 26), 0.62, 2),
				}):Play()
			end)
		end
	end
	local function fade(objs, to, t)
		for _, o in ipairs(objs) do TweenService:Create(o, TweenInfo.new(t), {TextTransparency = to}):Play() end
	end

	waitS(0.4)
	fade({xl, byl}, 0, 0.5)
	TweenService:Create(xlScale, TweenInfo.new(0.5, Enum.EasingStyle.Back), {Scale = 1}):Play()
	task.spawn(function()
		for i = 1, 6 do
			if skip then break end
			TweenService:Create(byGrad, TweenInfo.new(0.5), {Offset = Vector2.new(1, 0)}):Play()
			waitS(0.5)
			byGrad.Offset = Vector2.new(-1, 0)
		end
	end)
	waitS(2.8)
	fade({xl, byl}, 1, 0.4)
	TweenService:Create(chainGrp, TweenInfo.new(0.4), {GroupTransparency = 1}):Play(); waitS(0.5)
	fade({aw}, 0, 0.5); waitS(1.9)
	fade({aw}, 1, 0.4); waitS(0.5)

	TweenService:Create(layer, TweenInfo.new(0.4), {GroupTransparency = 1}):Play()
	introDone = true
	applyScale()
	showWin()
	task.wait(0.5)
	layer:Destroy()
end)
