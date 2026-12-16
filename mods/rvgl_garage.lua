-- ################################################################################################################################ --
-- RVGL Garage                                                                                                                       --
-- This script shows the player's car name, car folder, color (skin) and the stats from parameters.txt in Time Trial and Practice.  --
-- The panel shows the car box on the left with the car number and the car count, the name line, stat icons with values on the right. --
-- Press C to change the car color. Press X to show or hide the panel.                                                             --
-- The panel text follows the game language (ml.get_game_language).                                                                 --
-- The panel text uses a bitmap font made from DejaVu Sans Bold (mods/fonts/DejaVuSans-Bold.ttf).                           --
-- ################################################################################################################################ --

-- Utility script(s) inclusion:
---------------------------------------------------------------------------------------------------------------------------------------
--@require custom_gui_utility.lua
local draw_frame = ml.get_shared_function("custom_gui_utility::draw_frame")
local draw_carbox_by_model = ml.get_shared_function("custom_gui_utility::draw_carbox_by_model")
---------------------------------------------------------------------------------------------------------------------------------------

local GAME_MODE_TIME_TRIAL = 1
local GAME_MODE_PRACTICE = 8
local KEY_C = 99            -- SDL keycode for the C key
local KEY_X = 120           -- SDL keycode for the X key (show / hide the panel)

-- parameters.txt stores TopEnd in world units per second.
-- One world unit is 5 mm, so TopEnd * 0.005 * 3.6 = TopEnd * 0.018 gives km/h.
local SPEED_TO_KMH = 0.018
local KMH_TO_MPH = 0.621371
local KMH_TO_FPM = 54.6807   -- feet per minute

-- SpeedUnits in profile.ini:
-- 0 = MPH, 1 = Scaled MPH, 2 = FPM, 3 = KPH, 4 = Scaled KPH.
-- Scaled units use the same factor as their plain unit.

-- Panel text per game language.
-- The names are the ones ml.get_game_language() returns.
-- "aliases" are lower case name parts, used if the exact name is not found.
local LOCALES = {
    ["English"] = {
        aliases = { "english", "eng" },
        speed = "Top Speed", turn = "Turn", class = "Class", color = "Color",
        change_color = "change color", no_stats = "parameters.txt not found",
        no_colors = "No other colors for this car",
        car_count = "Cars", name = "Name", hide = "Hide", show = "Show",
        classes = { "Rookie", "Amateur", "Advanced", "Semi-Pro", "Pro", "Super Pro" },
        engines = { "Electric", "Glow", "Special" },
    },
    ["Türkçe"] = {
        aliases = { "türk", "turk" },
        speed = "Azami Sürat", turn = "Viraj", class = "Seviye", color = "Renk",
        change_color = "Rengi seç", no_stats = "parameters.txt yok",
        no_colors = "Bu arabada tek renk var",
        car_count = "Araba sayısı", name = "Ad", hide = "Gizle", show = "Göster",
        classes = { "Acemi", "Amatör", "İleri", "Semi-Pro", "Pro", "Süper Pro" },
        engines = { "Elektrik", "Glow", "Özel" },
    },
    ["Italiano"] = {
        aliases = { "italiano", "italian", "ita" },
        speed = "Velocità max", turn = "Sterzo", class = "Classe", color = "Colore",
        change_color = "cambia colore", no_stats = "parameters.txt non trovato",
        no_colors = "Nessun altro colore per questa auto",
        car_count = "Auto", name = "Nome", hide = "Nascondi", show = "Mostra",
        classes = { "Principiante", "Amatore", "Avanzato", "Semi-pro", "Pro", "Super pro" },
        engines = { "Elettrica", "Glow", "Speciale" },
    },
    ["Deutsch"] = {
        aliases = { "deutsch", "german", "deu" },
        speed = "Höchstgeschwindigkeit", turn = "Lenkung", class = "Klasse", color = "Farbe",
        change_color = "Farbe wechseln", no_stats = "parameters.txt nicht gefunden",
        no_colors = "Keine anderen Farben für dieses Auto",
        car_count = "Autos", name = "Name", hide = "Ausblenden", show = "Einblenden",
        classes = { "Anfänger", "Amateur", "Fortgeschritten", "Halbprofi", "Profi", "Superprofi" },
        engines = { "Elektro", "Glow", "Spezial" },
    },
    ["Français"] = {
        aliases = { "français", "francais", "french", "fra" },
        speed = "Vitesse max", turn = "Direction", class = "Classe", color = "Couleur",
        change_color = "changer la couleur", no_stats = "parameters.txt introuvable",
        no_colors = "Pas d'autre couleur pour cette voiture",
        car_count = "Voitures", name = "Nom", hide = "Masquer", show = "Afficher",
        classes = { "Débutant", "Amateur", "Avancé", "Semi-pro", "Pro", "Super pro" },
        engines = { "Électrique", "Glow", "Spécial" },
    },
    ["Español"] = {
        aliases = { "español", "espanol", "spanish", "spa" },
        speed = "Velocidad máx", turn = "Giro", class = "Clase", color = "Color",
        change_color = "cambiar color", no_stats = "parameters.txt no encontrado",
        no_colors = "Este coche no tiene otros colores",
        car_count = "Coches", name = "Nombre", hide = "Ocultar", show = "Mostrar",
        classes = { "Novato", "Aficionado", "Avanzado", "Semi-pro", "Pro", "Súper pro" },
        engines = { "Eléctrico", "Glow", "Especial" },
    },
    ["Português"] = {
        aliases = { "português", "portugues", "portuguese", "por" },
        speed = "Velocidade máx", turn = "Curva", class = "Classe", color = "Cor",
        change_color = "mudar cor", no_stats = "parameters.txt não encontrado",
        no_colors = "Este carro não tem outras cores",
        car_count = "Carros", name = "Nome", hide = "Ocultar", show = "Mostrar",
        classes = { "Novato", "Amador", "Avançado", "Semi-pro", "Pro", "Super pro" },
        engines = { "Elétrico", "Glow", "Especial" },
    },
    ["Nederlands"] = {
        aliases = { "nederlands", "dutch", "nld" },
        speed = "Topsnelheid", turn = "Stuur", class = "Klasse", color = "Kleur",
        change_color = "kleur wijzigen", no_stats = "parameters.txt niet gevonden",
        no_colors = "Geen andere kleuren voor deze auto",
        car_count = "Auto's", name = "Naam", hide = "Verbergen", show = "Tonen",
        classes = { "Beginner", "Amateur", "Gevorderd", "Semi-pro", "Pro", "Super pro" },
        engines = { "Elektrisch", "Glow", "Speciaal" },
    },
    ["Svenska"] = {
        aliases = { "svenska", "swedish", "swe" },
        speed = "Toppfart", turn = "Styrning", class = "Klass", color = "Färg",
        change_color = "byt färg", no_stats = "parameters.txt hittades inte",
        no_colors = "Inga andra färger för denna bil",
        car_count = "Bilar", name = "Namn", hide = "Dölj", show = "Visa",
        classes = { "Nybörjare", "Amatör", "Avancerad", "Semi-pro", "Pro", "Superpro" },
        engines = { "Elektrisk", "Glow", "Special" },
    },
    ["Polski"] = {
        aliases = { "polski", "polish", "pol" },
        speed = "Prędkość maks", turn = "Skręt", class = "Klasa", color = "Kolor",
        change_color = "zmień kolor", no_stats = "nie znaleziono parameters.txt",
        no_colors = "Ten samochód nie ma innych kolorów",
        car_count = "Samochody", name = "Nazwa", hide = "Ukryj", show = "Pokaż",
        classes = { "Nowicjusz", "Amator", "Zaawansowany", "Półpro", "Pro", "Super pro" },
        engines = { "Elektryczny", "Glow", "Specjalny" },
    },
    ["Euskara"] = {
        aliases = { "euskara", "basque", "eus" },
        speed = "Abiadura max", turn = "Bira", class = "Maila", color = "Kolorea",
        change_color = "kolorea aldatu", no_stats = "parameters.txt ez da aurkitu",
        no_colors = "Auto honek ez du beste kolorerik",
        car_count = "Autoak", name = "Izena", hide = "Ezkutatu", show = "Erakutsi",
        classes = { "Hasiberria", "Amateurra", "Aurreratua", "Erdi-pro", "Pro", "Super pro" },
        engines = { "Elektrikoa", "Glow", "Berezia" },
    },
    ["Čeština"] = {
        aliases = { "čeština", "cestina", "czech", "ces" },
        speed = "Nejvyšší rychlost", turn = "Zatáčení", class = "Třída", color = "Barva",
        change_color = "změnit barvu", no_stats = "parameters.txt nenalezen",
        no_colors = "Tento vůz nemá jiné barvy",
        car_count = "Auta", name = "Název", hide = "Skrýt", show = "Zobrazit",
        classes = { "Začátečník", "Amatér", "Pokročilý", "Poloprofi", "Profesionál", "Superprofi" },
        engines = { "Elektrický", "Glow", "Speciální" },
    },
    ["Magyar"] = {
        aliases = { "magyar", "hungarian", "hun" },
        speed = "Végsebesség", turn = "Kanyar", class = "Osztály", color = "Szín",
        change_color = "szín váltása", no_stats = "parameters.txt nem található",
        no_colors = "Ennek az autónak nincs más színe",
        car_count = "Autók", name = "Név", hide = "Elrejtés", show = "Mutat",
        classes = { "Kezdő", "Amatőr", "Haladó", "Félprofi", "Profi", "Szuperprofi" },
        engines = { "Elektromos", "Glow", "Különleges" },
    },
    ["Lietuvių"] = {
        aliases = { "lietuvių", "lietuviu", "lithuanian", "lit" },
        speed = "Maks. greitis", turn = "Posūkis", class = "Klasė", color = "Spalva",
        change_color = "keisti spalvą", no_stats = "parameters.txt nerastas",
        no_colors = "Šis automobilis neturi kitų spalvų",
        car_count = "Automobiliai", name = "Pavadinimas", hide = "Slėpti", show = "Rodyti",
        classes = { "Pradedantysis", "Mėgėjas", "Pažengęs", "Pusiau profesionalas", "Profesionalas", "Super profesionalas" },
        engines = { "Elektrinis", "Glow", "Specialus" },
    },
    ["Română"] = {
        aliases = { "română", "romana", "romanian", "ron" },
        speed = "Viteză maximă", turn = "Viraj", class = "Clasă", color = "Culoare",
        change_color = "schimbă culoarea", no_stats = "parameters.txt negăsit",
        no_colors = "Această mașină nu are alte culori",
        car_count = "Mașini", name = "Nume", hide = "Ascunde", show = "Arată",
        classes = { "Începător", "Amator", "Avansat", "Semi-pro", "Pro", "Super pro" },
        engines = { "Electric", "Glow", "Special" },
    },
    ["Srpski"] = {
        aliases = { "srpski", "serbian", "srp" },
        speed = "Maks. brzina", turn = "Skretanje", class = "Klasa", color = "Boja",
        change_color = "promeni boju", no_stats = "parameters.txt nije pronađen",
        no_colors = "Ovaj auto nema druge boje",
        car_count = "Automobili", name = "Naziv", hide = "Sakrij", show = "Prikaži",
        classes = { "Početnik", "Amater", "Napredni", "Polu-pro", "Pro", "Super pro" },
        engines = { "Električni", "Glow", "Specijalni" },
    },
    ["Slovenčina"] = {
        aliases = { "slovenčina", "slovencina", "slovak", "slk" },
        speed = "Max. rýchlosť", turn = "Zatáčanie", class = "Trieda", color = "Farba",
        change_color = "zmeniť farbu", no_stats = "parameters.txt sa nenašiel",
        no_colors = "Toto auto nemá iné farby",
        car_count = "Autá", name = "Názov", hide = "Skryť", show = "Zobraziť",
        classes = { "Začiatočník", "Amatér", "Pokročilý", "Poloprofesionál", "Profesionál", "Superprofesionál" },
        engines = { "Elektrický", "Glow", "Špeciálny" },
    },
    ["Slovenščina"] = {
        aliases = { "slovenščina", "slovenscina", "slovenian", "slv" },
        speed = "Najv. hitrost", turn = "Zavijanje", class = "Razred", color = "Barva",
        change_color = "spremeni barvo", no_stats = "parameters.txt ni najden",
        no_colors = "Ta avto nima drugih barv",
        car_count = "Avtomobili", name = "Ime", hide = "Skrij", show = "Prikaži",
        classes = { "Začetnik", "Amater", "Napredni", "Polprofesionalec", "Profesionalec", "Super profesionalec" },
        engines = { "Električni", "Glow", "Posebni" },
    },
    ["Indonesian"] = {
        aliases = { "indonesian", "ind" },
        speed = "Kecepatan maks", turn = "Belokan", class = "Kelas", color = "Warna",
        change_color = "ganti warna", no_stats = "parameters.txt tidak ditemukan",
        no_colors = "Mobil ini tidak punya warna lain",
        car_count = "Mobil", name = "Nama", hide = "Sembunyikan", show = "Tampilkan",
        classes = { "Pemula", "Amatir", "Mahir", "Semi-pro", "Pro", "Super pro" },
        engines = { "Listrik", "Glow", "Khusus" },
    },
}

local ENGINE_NAMES = { "Electric", "Glow", "Special" }

-- Panel bitmap font (mods/images/panel_font.png), made from DejaVu Sans Bold (DejaVuSans-Bold.ttf).
-- DejaVu fonts use a permissive license compatible with the MIT License (see fonts/DejaVuSans-LICENSE.txt).
-- The modloader TTF text call drops Turkish letters, so the panel uses this bitmap.
-- It has glyphs for code points 32-126 and 160-383, with height 22 pixels for each row.
-- FONT_WIDTHS holds the cell width of each glyph, in code point order.
local FONT_PATH = "mods/images/panel_font.png"
local FONT_ROW_H = 22
local FONT_ATLAS_W = 1024
local FONT_WIDTHS = "5,7,8,12,10,15,13,5,7,7,8,12,6,6,6,6,10,10,10,10,10,10,10,10,10,10,6,6,12,12,12,9,14,11,11,11,12,10,10,12,12,6,7,12,9,14,12,12,11,12,11,11,10,12,11,16,11,12,11,7,6,7,12,7,7,10,11,9,11,10,7,11,10,5,6,10,5,15,10,10,11,11,7,9,7,10,10,13,10,10,9,10,6,10,12,5,7,10,10,9,10,6,7,7,14,8,10,12,1,14,7,7,12,7,7,7,11,9,6,7,7,8,10,15,15,15,9,11,11,11,11,11,11,16,11,10,10,10,10,6,6,6,6,12,12,12,12,12,12,12,12,12,12,12,12,12,12,11,11,10,10,10,10,10,10,15,9,10,10,10,10,6,6,6,5,10,10,10,10,10,10,10,12,10,10,10,10,10,10,11,10,11,10,11,10,11,10,11,9,11,9,11,9,11,9,12,13,12,11,10,10,10,10,10,10,10,10,10,10,12,11,12,11,12,11,12,11,12,11,14,12,6,5,6,5,6,5,6,5,6,5,11,10,7,6,12,10,10,9,5,9,5,9,7,9,8,10,7,12,10,12,10,12,10,14,12,10,12,10,12,10,12,10,17,16,11,8,11,7,11,7,11,9,11,9,11,9,11,9,10,7,10,8,10,7,12,10,12,10,12,10,12,10,12,10,12,11,16,13,12,10,12,11,9,11,9,11,9,7"

local FONT_GLYPHS = {}
for widths in FONT_WIDTHS:gmatch("[^%s]+") do
    local x, row = 0, 0
    local cp = 32
    for w in widths:gmatch("%d+") do
        w = tonumber(w)
        if x + w > FONT_ATLAS_W then
            x = 0
            row = row + 1
        end
        FONT_GLYPHS[cp] = { x = x, y = row * FONT_ROW_H, w = w }
        x = x + w
        if cp == 126 then cp = 160 else cp = cp + 1 end
    end
end

-- Letters outside the atlas are written as their plain ASCII letter.
local ASCII_MAP = {
    [0x400] = "A", [0x401] = "E", [0x410] = "A", [0x430] = "a",
}

-- Converts UTF-8 text to a list of code points.
local function utf8_codes(text)
    local out = {}
    local i = 1
    while i <= #text do
        local b = string.byte(text, i)
        if b < 0x80 then
            out[#out + 1] = b
            i = i + 1
        else
            local len, code
            if b >= 0xF0 then
                len, code = 4, b - 0xF0
            elseif b >= 0xE0 then
                len, code = 3, b - 0xE0
            elseif b >= 0xC0 then
                len, code = 2, b - 0xC0
            else
                len, code = 1, b
            end
            for k = 1, len - 1 do
                local c = string.byte(text, i + k) or 0
                code = code * 64 + (c - 0x80)
            end
            out[#out + 1] = code
            i = i + len
        end
    end
    return out
end

local function add_glyph(items, cp)
    local g = FONT_GLYPHS[cp] or FONT_GLYPHS[63]
    items[#items + 1] = g
    return g.w
end

-- Returns the glyph list and the pixel width of a text line at scale 1.0.
local function layout_line(text)
    local items = {}
    local total = 0
    for _, cp in ipairs(utf8_codes(text or "")) do
        if FONT_GLYPHS[cp] then
            total = total + add_glyph(items, cp)
        else
            local plain = ASCII_MAP[cp]
            if plain then
                for k = 1, #plain do
                    total = total + add_glyph(items, string.byte(plain, k))
                end
            else
                total = total + add_glyph(items, 63)
            end
        end
    end
    return items, total
end

-- Pixel width of a text at the given scale.
local function text_width(text, scale)
    local _, w = layout_line(text)
    return w * scale
end

-- Draws a text line from the panel font. y is the top of the line box.
-- text can be a string or a glyph list from layout_line.
local function draw_line(x, y, text, scale, r, g, b, a)
    local items
    if type(text) == "table" then
        items = text
    else
        items = layout_line(text)
    end
    for _, gl in ipairs(items) do
        ml.draw_image_part(FONT_PATH, x, y, gl.w * scale, FONT_ROW_H * scale, gl.x, gl.y, gl.w, FONT_ROW_H, r, g, b, a)
        x = x + gl.w * scale
    end
end

-- Panel icons (mods/images/panel_icons.png): 7 white icons in one row, 96 pixels each.
-- 0 = speed gauge, 1 = turning arrow, 2 = bolt, 3 = gears, 4 = palette, 5 = circle button, 6 = eye.
local ICON_PATH = "mods/images/panel_icons.png"
local ICON_CELL = 96

local locale = LOCALES["English"]
local locale_language = nil  -- last game language name
local car_name = ""
local car_folder = ""
local last_model_id = nil
local skin_count = 0
local stats = nil           -- stats read from parameters.txt
local speed_units = 0       -- player setting from profile.ini (0 = MPH)
local speed_units_checked_at = 0 -- last time the SpeedUnits setting was read (ml.time_now)
local panel_visible = true  -- X key toggles the panel

-- Cached panel data. The layout is rebuilt only when the car, color, language
-- or speed unit changes (see update), not on every frame.
local car_index = 0
local car_total = 0
local panel_layout = nil
local panel_key = {}
local stats_cache = {}          -- parameters.txt values per car folder
local menu_was_open = false -- a game menu (for example the pause menu) was shown last frame
local menu_race_time = nil   -- race time while the last menu was open
local waiting_for_race = false -- a menu was closed, the race time has not moved yet

-- The panel waits a short time after the start, so it does not cover the GO! text.
local PANEL_START_DELAY = 1.2

-- Last car driven in a race (cheats like Changeling change the car during the race).
-- When the race ends and the frontend is back, this car is selected in the menu.
local last_race_model = nil
local last_race_skin = nil
local was_in_race = false
local pending_car_model = nil
local pending_car_skin = nil
local record_checked = false -- the saved car record was read in the frontend
local frontend_seen = true -- the frontend was on screen after the last race
local restore_car_in_race = false -- a race started without the frontend (Next Track): keep the car

-- Saved car record: model id and skin id of the last driven car.
-- The menu itself can save the car. This file also keeps it when the game is
-- closed with Alt+F4 during a race.
local CAR_RECORD_PATH = "mods/rvgl_garage_car.txt"
local last_saved_car = nil

local function load_car_record()
    if not ml.file_exists(CAR_RECORD_PATH) then return nil end
    local text = ml.read_file(CAR_RECORD_PATH)
    if not text then return nil end
    local model, skin = text:match("(%d+)%s*,%s*(%-?%d+)")
    return tonumber(model), tonumber(skin)
end

local function save_car_record(model, skin)
    if model == nil then return end
    local key = tostring(model) .. "," .. tostring(skin or -1)
    if key == last_saved_car then return end
    last_saved_car = key
    ml.write_file(CAR_RECORD_PATH, key)
end

local function detect_locale()
    local name = ml.get_game_language() or "English"
    if LOCALES[name] then return LOCALES[name] end

    local key = name:lower()
    for _, candidate in pairs(LOCALES) do
        for _, alias in ipairs(candidate.aliases) do
            if key:find(alias, 1, true) then return candidate end
        end
    end
    return LOCALES["English"]
end

-- Uses the current game language. Call it often so an in-game language
-- change shows up without a restart.
local function refresh_locale()
    local name = ml.get_game_language() or "English"
    if name == locale_language then return end
    locale_language = name
    locale = detect_locale()
end

local function reset_state()
    car_name = ""
    car_folder = ""
    last_model_id = nil
    skin_count = 0
    stats = nil
    car_index = 0
    car_total = 0
    panel_layout = nil
    panel_visible = true
    menu_was_open = false
    menu_race_time = nil
    waiting_for_race = false
end

function init()
    locale_language = nil
    refresh_locale()
    reset_state()
end

function on_race_start()
    refresh_locale()
    reset_state()
    -- Next Track starts without the frontend: the game loads the profile car,
    -- so put the last driven car back. apply_last_car_to_race runs in update,
    -- when the race is active and before the car is recorded again.
    restore_car_in_race = not frontend_seen
    frontend_seen = false
end

function on_level_start()
    reset_state()
end

-- True during a loading screen or while a game menu is open. The frontend car
-- must not be changed then: doing so breaks a race restart and the game stays
-- on the loading screen.
local function is_busy_screen()
    if ml.is_in_loading_screen() then return true end
    local gui = ml.get_gui()
    return gui ~= nil and gui ~= -1
end

-- Selects the last driven car in the frontend, so the menu shows it and the game
-- saves it as the player's car (CarDir1 in profile.ini).
local function apply_pending_car()
    if pending_car_model == nil then return end
    if ml.is_in_race() or is_busy_screen() then return end
    -- set_frontend_selected_carbox returns nil, so check the result with the getter.
    ml.set_frontend_selected_carbox(pending_car_model)
    if ml.get_frontend_selected_carbox() == pending_car_model then
        if pending_car_skin ~= nil then
            ml.set_frontend_selected_skin(pending_car_skin)
        end
        pending_car_model = nil
        pending_car_skin = nil
    end
end

-- Copies the race car into the frontend selection while racing. The game uses
-- this selection for the Next Track loading screen and for the next race, so
-- the loading screen already shows the car that is driven in the race.
local synced_frontend_model = nil
local synced_frontend_skin = nil
local function sync_frontend_car(model, skin)
    if model == nil or is_busy_screen() then return end
    if skin ~= nil and skin < 0 then skin = nil end
    if model == synced_frontend_model and skin == synced_frontend_skin then return end
    if ml.get_frontend_selected_carbox() ~= model then
        ml.set_frontend_selected_carbox(model)
    end
    if skin ~= nil and ml.get_frontend_selected_skin() ~= skin then
        ml.set_frontend_selected_skin(skin)
    end
    synced_frontend_model = model
    synced_frontend_skin = skin
end

-- Writes the race car folder into CarDir1 of the player's profile.ini.
-- The game takes the car name on the Next Track loading screen from there.
local last_profile_car_dir = nil
local function write_profile_car(model)
    local profile = ml.get_current_profile_name()
    local folder = ml.get_car_folder_from_model(model)
    if not profile or not folder or folder == last_profile_car_dir then return end
    local path = "profiles/" .. profile .. "/profile.ini"
    if not ml.file_exists(path) then return end
    local text = ml.read_file(path)
    if not text then return end
    local changed = false
    local new_text = text:gsub('(CarDir1%s*=%s*")([^"]*)(")', function(a, b, c)
        if b == folder then return a .. b .. c end
        changed = true
        return a .. folder .. c
    end, 1)
    if changed then
        ml.write_file(path, new_text)
        last_profile_car_dir = folder
    else
        last_profile_car_dir = folder
    end
end

-- Puts the last driven car into the race. Used for Next Track, where the game
-- starts again with the profile car instead of the car shown on the panel.
local function apply_last_car_to_race()
    if not ml.is_in_race() then return end
    local model, skin = last_race_model, last_race_skin
    if model == nil then
        model, skin = load_car_record()
    end
    if model == nil then return end
    local current = ml.get_car_model(0)
    if current == nil then return end
    if skin ~= nil and skin < 0 then skin = nil end
    local skin_changed = skin ~= nil and skin ~= ml.get_car_skin(0)
    if current == model and not skin_changed then return end
    ml.set_car_model(0, model)
    if skin ~= nil then ml.set_car_skin(0, skin) end
    ml.refresh_car(0)
    ml.log(string.format("rvgl_garage: next track car kept: %d, skin %s", model, tostring(skin)))
end

-- Reads "Key value" pairs from a parameters.txt text.
local function parse_parameters(text)
    local values = {}
    if not text then return values end

    for line in text:gmatch("[^\r\n]+") do
        -- Skip comment lines, including the ";)" comment closer.
        if not line:match("^%s*;") then
            local key, value = line:match("^%s*([%a][%w_]*)%s+(%S+)")
            if key and value and values[key] == nil then
                values[key] = value
            end
        end
    end
    return values
end

-- Reads the SpeedUnits setting. The game holds the current value in memory;
-- profile.ini is not written until the profile is saved, so it is only a fallback.
local function read_speed_units()
    if ml.get_settings_speed_units then
        local value = ml.get_settings_speed_units()
        if value ~= nil then return value end
    end
    local profile = ml.get_current_profile_name()
    if not profile then return 0 end
    local text = ml.read_file("profiles/" .. profile .. "/profile.ini")
    if not text then
        text = ml.read_file("profiles/" .. profile:lower() .. "/profile.ini")
    end
    if not text then return 0 end
    local value = text:match("SpeedUnits%s*=%s*(%-?%d+)")
    return tonumber(value) or 0
end

local function read_car_stats(folder)
    if not folder or folder == "" then return nil end
    local cached = stats_cache[folder]
    if cached ~= nil then return cached or nil end  -- false = file is missing

    local path = "cars/" .. folder .. "/parameters.txt"
    if not ml.file_exists(path) then
        stats_cache[folder] = false
        return nil
    end
    local values = parse_parameters(ml.read_file(path))
    stats_cache[folder] = values
    return values
end

-- List of car folders: only entries like cars/<name>/ with a parameters.txt file.
-- Skins and model copies are not counted.
local car_folders = nil
local function get_car_folders()
    if car_folders then return car_folders end
    car_folders = {}
    local entries = ml.list_files("cars")
    if entries then
        for _, name in ipairs(entries) do
            if ml.file_exists("cars/" .. name .. "/parameters.txt") then
                car_folders[#car_folders + 1] = name
            end
        end
    end
    table.sort(car_folders)
    return car_folders
end

-- Position of the car folder in the sorted list (1-based).
local function get_car_index(folder)
    if not folder then return nil end
    local key = folder:lower()
    for i, name in ipairs(get_car_folders()) do
        if name:lower() == key then return i end
    end
    return nil
end

-- Read the car info again when the model changes.
-- Cheats like Changeling change the model during the race.
local function refresh_car_info(model_id)
    last_model_id = model_id
    car_name = ml.get_car_name(0)
    car_folder = ml.get_car_folder(0)
    if model_id and (not car_name or car_name == "") then
        car_name = ml.get_car_name_from_model(model_id)
    end
    if model_id and (not car_folder or car_folder == "") then
        car_folder = ml.get_car_folder_from_model(model_id)
    end
    car_name = car_name or "?"
    car_folder = car_folder or "?"

    -- The total already includes the original color: 1 means only one color.
    -- Skin ids then go from 0 to total - 1.
    local total = 0
    if model_id then total = ml.get_car_model_total_skins(model_id) or 0 end
    if total < 1 then total = 1 end
    skin_count = total

    stats = read_car_stats(car_folder)
    car_index = get_car_index(car_folder) or 0
    car_total = #get_car_folders()
    speed_units = read_speed_units()
    speed_units_checked_at = ml.time_now()
end

local function change_color()
    -- A car with one color has nothing to change.
    if skin_count <= 1 then return end
    local current = ml.get_car_skin(0) or 0
    if current < 0 or current >= skin_count then current = 0 end
    local next_skin = (current + 1) % skin_count
    if ml.set_car_skin(0, next_skin) then
        ml.refresh_car(0)
    end
end

local function number_of(value)
    if not value then return nil end
    return tonumber(value)
end

-- Small speed calculator: reads TOP_END in world units and converts it
-- to the unit in the player's SpeedUnits setting.
-- Returns the number text and the unit text.
local function top_end_to_speed(top_end)
    local kmh = top_end * SPEED_TO_KMH
    if speed_units == 3 or speed_units == 4 then
        return string.format("%d", math.floor(kmh + 0.5)), "km/h"
    elseif speed_units == 2 then
        return string.format("%d", math.floor(kmh * KMH_TO_FPM + 0.5)), "ft/min"
    else
        return string.format("%d", math.floor(kmh * KMH_TO_MPH + 0.5)), "mph"
    end
end

-- Returns the stat texts: speed, acceleration, class and handling.
-- Numbers stay on the first line. Text that follows a number goes to the second line.
local function get_stat_texts()
    if not stats then return nil end

    local speed_text, speed_unit = "?", nil
    local top_end = number_of(stats["TopEnd"])
    if top_end then
        speed_text, speed_unit = top_end_to_speed(top_end)
    end

    local acc_text = "?"
    local acc = number_of(stats["Acc"])
    if acc then
        acc_text = string.format("%.2f", acc)
    end

    local class_text = "?"
    local engine_text = nil
    local rating = number_of(stats["Rating"])
    local engine = number_of(stats["Class"])
    local rating_name = rating and locale.classes[rating + 1]
    local engine_name = engine and (locale.engines or ENGINE_NAMES)[engine + 1]
    if rating_name then
        class_text = rating_name
        engine_text = engine_name
    elseif engine_name then
        class_text = engine_name
    end

    local turn_text, turn_rate = "?", nil
    local handling = number_of(stats["Handling"])
    local steer_rate = number_of(stats["SteerRate"])
    if handling then
        turn_text = string.format("%d", math.floor(handling + 0.5))
        if steer_rate then turn_rate = string.format("(%.2f)", steer_rate) end
    elseif steer_rate then
        turn_text = string.format("%.2f", steer_rate)
    end

    return {
        speed = speed_text,
        speed_unit = speed_unit,
        acc = acc_text,
        class = class_text,
        engine = engine_text,
        turn = turn_text,
        steer = turn_rate,
    }
end

local function draw_icon(index, x, y, size, r, g, b, a)
    ml.draw_image_part(ICON_PATH, x, y, size, size, index * ICON_CELL, 0, ICON_CELL, ICON_CELL, r, g, b, a)
end

local PANEL = {
    scale = 1.6, header_scale = 1.65, index_scale = 1.75, c_scale = 1.3,
    pad_x = 34, pad_y = 28, gap = 10, carbox = 164, icon_size = 50, col_gap = 28,
    orange = { 245, 130, 32 },
}

-- Builds everything about the panel that does not change every frame:
-- glyph lists, text widths and the box size. p holds the car data.
--   left:  car box with an orange frame and the car number / car count below it
--   right: name line, then icons with values: speed, acceleration, class, handling, color
--   the C button sits under the color value and changes the car color
local function build_panel_layout(p)
    local K = PANEL
    local scale, header_scale, index_scale = K.scale, K.header_scale, K.index_scale
    local gap, carbox, icon_size, col_gap = K.gap, K.carbox, K.icon_size, K.col_gap
    local line_h = FONT_ROW_H * scale
    local header_h = FONT_ROW_H * header_scale
    local index_h = FONT_ROW_H * index_scale

    -- Name line
    local header_items, header_w = layout_line(string.format("%s: %s  |  %s", locale.name or "Ad", p.name, p.folder))
    header_w = header_w * header_scale

    -- Columns: icon, first value line and an optional second value line
    local cols = {}
    if p.stats then
        cols = {
            { icon = 0, text = p.stats.speed, sub = p.stats.speed_unit },
            { icon = 1, text = p.stats.acc },
            { icon = 2, text = p.stats.class, sub = p.stats.engine },
            { icon = 3, text = p.stats.turn, sub = p.stats.steer },
        }
    else
        cols[#cols + 1] = { icon = nil, text = locale.no_stats }
    end
    cols[#cols + 1] = { icon = 4, text = string.format("%02d/%02d", p.skin, p.skins), button = "C" }
    cols[#cols + 1] = { icon = 6, text = locale.hide or "Hide", button = "X" }

    local row_w = 0
    local has_second = false
    for _, c in ipairs(cols) do
        local items, w = layout_line(c.text)
        c.items = items
        c.text_w = w * scale
        c.w = c.text_w
        if c.icon then c.w = math.max(c.w, icon_size) end
        if c.sub then
            local sub_items, sub_w = layout_line(c.sub)
            c.sub_items = sub_items
            c.sub_w = sub_w * scale
            c.w = math.max(c.w, c.sub_w)
            has_second = true
        end
        if c.button then
            c.key_items, c.key_w = layout_line(c.button)
            c.key_w = c.key_w * K.c_scale
            c.w = math.max(c.w, icon_size)
            has_second = true
        end
        row_w = row_w + c.w
    end
    row_w = row_w + (#cols - 1) * col_gap

    -- Car number / car count line under the car box
    local index_items, index_w = layout_line(string.format("%03d/%03d", p.car_index or 0, p.car_total or 0))
    index_w = index_w * index_scale
    local left_w = math.max(carbox, index_w)

    local left_h = carbox + gap + index_h
    local second_h = has_second and (2 + math.max(line_h, icon_size)) or 0
    local right_h = header_h + gap + icon_size + 6 + line_h + second_h
    local inner_w = left_w + 26 + math.max(header_w, row_w)
    local inner_h = math.max(left_h, right_h)

    return {
        model_id = p.model_id,
        skins = p.skins,
        header_items = header_items,
        header_h = header_h,
        cols = cols,
        index_items = index_items,
        index_w = index_w,
        left_w = left_w,
        line_h = line_h,
        box_w = K.pad_x * 2 + inner_w,
        box_h = K.pad_y * 2 + inner_h,
    }
end

-- Draws a layout made by build_panel_layout. Only the screen position is
-- calculated here, because the screen size can change.
local function draw_panel(L)
    local K = PANEL
    local scale, c_scale = K.scale, K.c_scale
    local gap, carbox, icon_size, col_gap = K.gap, K.carbox, K.icon_size, K.col_gap
    local orange = K.orange

    local sw = ml.get_screen_size()
    local box_x = (sw / 2) - (L.box_w / 2)
    local box_y = 10

    -- Background
    ml.draw_rect(box_x, box_y, L.box_w, L.box_h, 0, 0, 0, 190)

    -- Re-Volt style frame in orange
    if draw_frame then
        draw_frame(box_x, box_y, L.box_w, L.box_h, orange[1], orange[2], orange[3], 255, 0.4)
    end

    -- Car box on the left
    local cx = box_x + K.pad_x
    local cy = box_y + K.pad_y
    ml.draw_rect(cx - 6, cy - 6, carbox + 12, carbox + 12, 0, 0, 0, 255)
    if draw_carbox_by_model and L.model_id then
        draw_carbox_by_model(L.model_id, cx, cy, carbox, carbox, 255, 255, 255, 255)
    end
    if draw_frame then
        draw_frame(cx - 6, cy - 6, carbox + 12, carbox + 12, orange[1], orange[2], orange[3], 255, 0.4)
    end

    -- Car number / car count
    draw_line(cx + (carbox - L.index_w) / 2, cy + carbox + gap, L.index_items, K.index_scale, 255, 255, 255, 255)

    -- Name line on the right
    local rx = box_x + K.pad_x + L.left_w + 26
    local ry = box_y + K.pad_y
    draw_line(rx, ry, L.header_items, K.header_scale, 255, 255, 255, 255)

    -- Icons row, values row and the second value row
    local icon_y = ry + L.header_h + gap
    local value_y = icon_y + icon_size + 6
    local second_y = value_y + L.line_h + 2
    local x = rx
    for _, c in ipairs(L.cols) do
        local col_cx = x + c.w / 2
        if c.icon then
            draw_icon(c.icon, col_cx - icon_size / 2, icon_y, icon_size, 255, 255, 255, 255)
        end
        draw_line(col_cx - c.text_w / 2, value_y, c.items, scale, 255, 255, 255, 255)
        if c.sub_items then
            draw_line(col_cx - c.sub_w / 2, second_y, c.sub_items, scale, 255, 255, 255, 255)
        end
        if c.button then
            -- Round button under the value: C changes the color, X hides the panel
            local dim = 255
            if c.button == "C" and (L.skins or 1) <= 1 then dim = 80 end
            draw_icon(5, col_cx - icon_size / 2, second_y, icon_size, dim, dim, dim, 255)
            draw_line(col_cx - c.key_w / 2, second_y + (icon_size - FONT_ROW_H * c_scale) / 2, c.key_items, c_scale, orange[1], orange[2], orange[3], 255)
        end
        x = x + c.w + col_gap
    end
end

-- True while the cached layout still matches the current car and settings.
local function layout_is_current(model_id, skin)
    local k = panel_key
    return panel_layout ~= nil
        and k.model == model_id
        and k.folder == car_folder
        and k.skin == skin
        and k.skins == skin_count
        and k.lang == locale_language
        and k.units == speed_units
end

-- Small hint shown while the panel is hidden.
local function draw_hidden_hint()
    local scale = 1.0
    local pad_x, pad_y = 16, 8
    local items, w = layout_line("X: " .. (locale.show or "Show"))
    local box_w = w * scale + pad_x * 2
    local box_h = FONT_ROW_H * scale + pad_y * 2
    local sw = ml.get_screen_size()
    local box_x = (sw - box_w) / 2
    local box_y = 10
    ml.draw_rect(box_x, box_y, box_w, box_h, 0, 0, 0, 160)
    draw_line(box_x + pad_x, box_y + pad_y, items, scale, 255, 255, 255, 255)
end

-- The panel works in Time Trial and Practice. Other modes are ignored.
local function is_supported_mode()
    local mode = ml.get_game_mode()
    return mode == GAME_MODE_TIME_TRIAL or mode == GAME_MODE_PRACTICE
end

function update(dt)
    -- Remember the current car while racing, in every game mode.
    if ml.is_in_race() then
        if restore_car_in_race then
            restore_car_in_race = false
            apply_last_car_to_race()
        end
        was_in_race = true
        local mid = ml.get_car_model(0)
        if mid ~= nil then
            last_race_model = mid
            last_race_skin = ml.get_car_skin(0)
            save_car_record(last_race_model, last_race_skin)
            sync_frontend_car(last_race_model, last_race_skin)
            if not is_busy_screen() then
                write_profile_car(last_race_model)
            end
        end
    elseif is_busy_screen() then
        -- Loading screen or open menu (for example the pause menu): wait.
        return
    elseif was_in_race then
        -- Back in the frontend: select the car that was driven last.
        frontend_seen = true
        was_in_race = false
        record_checked = true
        pending_car_model = last_race_model
        pending_car_skin = last_race_skin
        apply_pending_car()
        return
    else
        -- Fresh start (for example after Alt+F4 in a race): use the saved record.
        frontend_seen = true
        if not record_checked then
            record_checked = true
            local model, skin = load_car_record()
            if model then
                pending_car_model = model
                pending_car_skin = skin
            end
        end
        -- Try again while a pending car is waiting (frontend may still be loading).
        apply_pending_car()
        return
    end

    if not is_supported_mode() then return end
    if not ml.is_hud_enabled() then return end
    refresh_locale()

    -- A game menu is open (for example the pause menu): do not draw over it.
    local gui = ml.get_gui()
    local menu_open = gui ~= nil and gui ~= -1
    local now = ml.time_now()
    if menu_was_open and not menu_open then
        -- Back from the menu: read the speed unit setting at once.
        speed_units = read_speed_units()
        speed_units_checked_at = now
    end
    menu_was_open = menu_open

    -- The player can change the speed unit in the options. Read it again often.
    -- Use real time, because dt can be 0 while the game is paused.
    if now - speed_units_checked_at >= 0.25 then
        speed_units_checked_at = now
        speed_units = read_speed_units()
    end

    local race_time = ml.get_race_time()

    if menu_open then
        menu_race_time = race_time
        waiting_for_race = true
        return
    end

    -- After a menu closes, draw the panel only when the race time moves again.
    -- "Next track" and "Quit" close the pause menu too, but the race does not
    -- continue: the game shows a black screen and the loading screen while the
    -- old race is still reported as running. The race time stands still then.
    if waiting_for_race then
        if race_time == nil or race_time == menu_race_time then return end
        waiting_for_race = false
    end

    -- Hide the panel during the countdown, so it does not cover the GO! text.
    if not race_time or race_time < PANEL_START_DELAY then return end

    if not panel_visible then
        draw_hidden_hint()
        return
    end

    local model_id = ml.get_car_model(0)
    if model_id ~= last_model_id then
        refresh_car_info(model_id)
    end

    local skin = ml.get_car_skin(0) or 0
    if skin < 0 or skin >= skin_count then skin = 0 end

    -- Changeling and similar cheats change the model during the race. That is
    -- caught above (model_id ~= last_model_id) and here, so the layout follows.
    if not layout_is_current(model_id, skin) then
        panel_layout = build_panel_layout({
            model_id = model_id,
            name = car_name,
            folder = car_folder,
            car_index = car_index,
            car_total = car_total,
            skin = skin + 1,
            skins = skin_count,
            stats = get_stat_texts(),
        })
        panel_key.model = model_id
        panel_key.folder = car_folder
        panel_key.skin = skin
        panel_key.skins = skin_count
        panel_key.lang = locale_language
        panel_key.units = speed_units
    end

    draw_panel(panel_layout)
end

-- Keep the car when the game is closed with Alt+F4 during a race.
function on_quit()
    if last_race_model ~= nil then
        save_car_record(last_race_model, last_race_skin)
    end
end

function on_key_pressed(key, action, player_id)
    if not ml.is_in_race() then return end
    if not is_supported_mode() then return end
    if key == KEY_X then
        panel_visible = not panel_visible
    elseif key == KEY_C then
        change_color()
    end
end
