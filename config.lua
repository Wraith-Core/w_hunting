Config = {}

-- Interaction & distance limits
Config.Key               = 'J'
Config.InteractDistance  = 2.6
Config.ServerMaxDistance = 8.0
Config.HorseRange        = 7.0
Config.SpawnNpcDistance  = 60.0
Config.SellCarcassMs     = 2500
Config.SellFromHorse     = true
Config.Account           = 'cash' -- 'cash' | 'bank'
Config.SkinningRewards   = true   -- award meats & hides automatically when skinning animals in the wild
Config.SkinCooldownMs    = 3500   -- anti-spam cooldown between skinning rewards

-- Daily featured hunting demand (+25% cash on 2 items each UTC day)
Config.DailyBonus = {
    enabled    = true,
    count      = 2,
    multiplier = 1.25,
}

-- Quality multipliers for carried / horse carcasses (RDR2 GetPedQuality: 0=poor, 1=good, 2=perfect)
Config.QualityMultipliers = {
    poor    = 1.00,
    good    = 1.35,
    perfect = 1.75,
}

Config.Blip = {
    enabled = true,
    sprite  = 'blip_shop_butcher',
    scale   = 0.2,
}

-- 10 classic RDR2 butcher stall locations (x, y, z, npcHeading)
Config.Butchers = {
    { id = 'valentine',  label = 'loc_valentine',  coords = vec3(-341.05, 767.33, 116.70),   npc = vec4(-339.26, 767.70, 116.57, 103.16),   model = 'u_m_m_valbutcher_01' },
    { id = 'strawberry', label = 'loc_strawberry', coords = vec3(-1752.91, -394.74, 156.19), npc = vec4(-1753.14, -392.84, 156.24, 189.32), model = 's_m_m_unibutchers_01' },
    { id = 'blackwater', label = 'loc_blackwater', coords = vec3(-751.10, -1284.90, 43.28),  npc = vec4(-753.01, -1284.84, 43.47, 267.18),  model = 's_m_m_unibutchers_01' },
    { id = 'saintdenis', label = 'loc_saintdenis', coords = vec3(2816.37, -1322.24, 46.61),  npc = vec4(2817.68, -1323.25, 46.61, 54.59),   model = 's_m_m_unibutchers_01' },
    { id = 'rhodes',     label = 'loc_rhodes',     coords = vec3(1296.36, -1279.26, 75.84),  npc = vec4(1297.37, -1277.66, 75.88, 158.42),  model = 's_m_m_unibutchers_01' },
    { id = 'annesburg',  label = 'loc_annesburg',  coords = vec3(2937.32, 1310.64, 44.48),   npc = vec4(2935.50, 1310.40, 44.48, 87.14),   model = 's_m_m_unibutchers_01' },
    { id = 'vanhorn',    label = 'loc_vanhorn',    coords = vec3(2994.23, 571.79, 44.35),    npc = vec4(2992.47, 572.20, 44.37, 263.94),   model = 's_m_m_unibutchers_01' },
    { id = 'armadillo',  label = 'loc_armadillo',  coords = vec3(-3691.44, -2623.15, -13.75),npc = vec4(-3691.44, -2621.80, -13.75, 180.0), model = 's_m_m_unibutchers_01' },
    { id = 'tumbleweed', label = 'loc_tumbleweed', coords = vec3(-5508.10, -2947.73, -1.87), npc = vec4(-5509.83, -2947.27, -1.89, 256.49), model = 's_m_m_unibutchers_01' },
    { id = 'riggs',      label = 'loc_riggs',      coords = vec3(-1005.97, -541.00, 98.96),  npc = vec4(-1007.92, -541.30, 99.11, 281.41),  model = 's_m_m_unibutchers_01' },
}

-- Optional hunting supplies sold at the butcher stall
Config.Shop = {
    enabled = true,
    items = {
        { item = 'weapon_melee_knife', label = 'shop_knife',  price = 12 },
        { item = 'weapon_lasso',       label = 'shop_lasso',  price = 15 },
        { item = 'weapon_bow',         label = 'shop_bow',    price = 45 },
        { item = 'ammoarrownormal',    label = 'shop_arrows', price = 3, count = 5 },
    },
}

-- Animal carcasses accepted at the butcher & loot granted when skinned in the wild
-- All reward items match w_inventory's built-in bilingual catalog
Config.Animals = {
    [-1124266369] = { name = 'Grizzly Bear',       price = 16.0, loot = { { 'provision_big_game_meat', 2 }, { 'provision_bear_claw', 1 } } },
    [730092646]   = { name = 'Black Bear',         price = 12.0, loot = { { 'provision_big_game_meat', 2 }, { 'provision_bear_claw', 1 } } },
    [1654513481]  = { name = 'Panther',            price = 22.0, loot = { { 'provision_big_game_meat', 2 }, { 'provision_panther_fur', 1 } } },
    [90264823]    = { name = 'Cougar',             price = 20.0, loot = { { 'provision_big_game_meat', 2 }, { 'provision_cougar_fur', 1 } } },
    [-1963605336] = { name = 'Whitetail Buck',     price = 9.0,  loot = { { 'provision_mature_venison', 2 }, { 'provision_buck_fur', 1 }, { 'provision_buck_antlers', 1 } } },
    [1110710183]  = { name = 'Whitetail Deer',     price = 6.5,  loot = { { 'provision_mature_venison', 2 }, { 'provision_deer_hide', 1 } } },
    [-2021043433] = { name = 'Elk',                price = 11.0, loot = { { 'provision_mature_venison', 2 }, { 'provision_elk_fur', 1 }, { 'elkantler', 1 } } },
    [-1098441944] = { name = 'Moose',              price = 14.0, loot = { { 'provision_mature_venison', 3 }, { 'provision_moose_antler', 1 } } },
    [1556473961]  = { name = 'Bison',              price = 13.0, loot = { { 'provision_prime_beef', 3 }, { 'bisonhorn', 1 } } },
    [195700131]   = { name = 'Bull',               price = 10.0, loot = { { 'provision_prime_beef', 2 }, { 'bullhorn', 1 } } },
    [-50684386]   = { name = 'Cow',                price = 7.0,  loot = { { 'provision_prime_beef', 2 } } },
    [556355544]   = { name = 'Ox',                 price = 8.0,  loot = { { 'provision_prime_beef', 2 }, { 'oxhorn', 1 } } },
    [-1568716381] = { name = 'Bighorn Ram',        price = 7.5,  loot = { { 'mutton', 2 }, { 'ramhorn', 1 } } },
    [40345436]    = { name = 'Sheep',              price = 4.5,  loot = { { 'mutton', 2 }, { 'wool', 2 } } },
    [-753902995]  = { name = 'Alpine Goat',        price = 4.5,  loot = { { 'mutton', 1 }, { 'ramhorn', 1 } } },
    [2028722809]  = { name = 'Wild Boar',          price = 6.0,  loot = { { 'pork', 2 }, { 'porkfat', 1 } } },
    [1007418994]  = { name = 'Pig',                price = 4.5,  loot = { { 'pork', 2 }, { 'porkfat', 1 } } },
    [1751700893]  = { name = 'Peccary Pig',        price = 5.0,  loot = { { 'pork', 2 }, { 'porkfat', 1 } } },
    [1755643085]  = { name = 'Pronghorn',          price = 6.5,  loot = { { 'provision_mature_venison', 2 }, { 'pronghornh', 1 } } },
    [-1143398950] = { name = 'Timber Wolf',        price = 9.0,  loot = { { 'provision_big_game_meat', 1 }, { 'provision_wolf_fur', 1 }, { 'wolfheart', 1 } } },
    [-885451903]  = { name = 'Grey Wolf',          price = 8.0,  loot = { { 'provision_big_game_meat', 1 }, { 'provision_wolf_fur', 1 }, { 'wolftooth', 1 } } },
    [-829273561]  = { name = 'Small Wolf',         price = 7.0,  loot = { { 'provision_big_game_meat', 1 }, { 'provision_wolf_fur', 1 } } },
    [480688259]   = { name = 'Coyote',             price = 4.5,  loot = { { 'stringy', 1 }, { 'foxskin', 1 } } },
    [252669332]   = { name = 'American Red Fox',   price = 5.5,  loot = { { 'stringy', 1 }, { 'foxskin', 1 } } },
    [-1892280447] = { name = 'Alligator',          price = 10.0, loot = { { 'aligatormeat', 2 }, { 'provision_alligator_skin', 1 } } },
    [-1295720802] = { name = 'Small Alligator',    price = 7.0,  loot = { { 'aligatormeat', 1 }, { 'provision_alligator_skin', 1 } } },
    [759906147]   = { name = 'Beaver',             price = 5.5,  loot = { { 'stringy', 1 }, { 'beavertail', 1 } } },
    [-541762431]  = { name = 'Jackrabbit',         price = 3.0,  loot = { { 'stringy', 1 } } },
    [1458540991]  = { name = 'Raccoon',            price = 3.5,  loot = { { 'stringy', 1 } } },
    [-1211566332] = { name = 'Striped Skunk',      price = 3.5,  loot = { { 'stringy', 1 } } },
    [-1414989025] = { name = 'Virginia Possum',    price = 3.5,  loot = { { 'stringy', 1 } } },
    [-1134449699] = { name = 'Muskrat',            price = 3.5,  loot = { { 'stringy', 1 } } },
    [-407730502]  = { name = 'Snapping Turtle',    price = 4.5,  loot = { { 'herptile', 2 } } },
    [-1854059305] = { name = 'Green Iguana',       price = 4.0,  loot = { { 'herptile', 1 } } },
    [-593056309]  = { name = 'Desert Iguana',      price = 4.0,  loot = { { 'herptile', 1 } } },
    [457416415]   = { name = 'Gila Monster',       price = 4.5,  loot = { { 'herptile', 1 } } },
    [-229688157]  = { name = 'Water Snake',        price = 3.5,  loot = { { 'stringy', 1 }, { 'wsnakeskin', 1 } } },
    [-1790499186] = { name = 'Red Boa Snake',      price = 4.5,  loot = { { 'stringy', 1 }, { 'boaskin', 1 } } },
    [1464167925]  = { name = 'Fer-De-Lance Snake', price = 4.5,  loot = { { 'stringy', 1 }, { 'boaskin', 1 } } },
    [846659001]   = { name = 'Rattlesnake',        price = 4.0,  loot = { { 'stringy', 1 }, { 'wsnakeskin', 1 } } },
    [545068538]   = { name = 'Western Rattlesnake',price = 4.0,  loot = { { 'stringy', 1 }, { 'wsnakeskin', 1 } } },
    [-466054788]  = { name = 'Wild Turkey',        price = 4.0,  loot = { { 'provision_plump_bird_meat', 2 }, { 'birdfeather', 2 } } },
    [-2011226991] = { name = 'Wild Turkey',        price = 4.0,  loot = { { 'provision_plump_bird_meat', 2 }, { 'birdfeather', 2 } } },
    [-166054593]  = { name = 'Wild Turkey',        price = 4.0,  loot = { { 'provision_plump_bird_meat', 2 }, { 'birdfeather', 2 } } },
    [-1003616053] = { name = 'Duck',               price = 3.0,  loot = { { 'provision_plump_bird_meat', 1 }, { 'duckfat', 1 }, { 'birdfeather', 2 } } },
    [723190474]   = { name = 'Canada Goose',       price = 3.5,  loot = { { 'provision_plump_bird_meat', 1 }, { 'duckfat', 1 }, { 'birdfeather', 2 } } },
    [1416324601]  = { name = 'Pheasant',           price = 3.5,  loot = { { 'provision_plump_bird_meat', 1 }, { 'birdfeather', 2 } } },
    [2079703102]  = { name = 'Prairie Chicken',    price = 3.0,  loot = { { 'provision_plump_bird_meat', 1 }, { 'chickenheart', 1 }, { 'birdfeather', 1 } } },
    [-2063183075] = { name = 'Chicken',            price = 2.5,  loot = { { 'provision_plump_bird_meat', 1 }, { 'chickenheart', 1 } } },
    [2023522846]  = { name = 'Rooster',            price = 2.5,  loot = { { 'provision_plump_bird_meat', 1 }, { 'birdfeather', 2 } } },
    [1459778951]  = { name = 'Bald Eagle',         price = 7.0,  loot = { { 'provision_plump_bird_meat', 1 }, { 'birdfeather', 3 } } },
    [-2145890973] = { name = 'Hawk',               price = 5.0,  loot = { { 'provision_plump_bird_meat', 1 }, { 'birdfeather', 2 } } },
    [-861544272]  = { name = 'Great Horned Owl',   price = 5.5,  loot = { { 'provision_plump_bird_meat', 1 }, { 'birdfeather', 2 } } },
    [1095117488]  = { name = 'Great Blue Heron',   price = 5.5,  loot = { { 'provision_plump_bird_meat', 1 }, { 'birdfeather', 3 } } },
    [831859211]   = { name = 'Egret',              price = 6.0,  loot = { { 'provision_plump_bird_meat', 1 }, { 'birdfeather', 3 } } },
    [-1076508705] = { name = 'Roseate Spoonbill',  price = 6.0,  loot = { { 'provision_plump_bird_meat', 1 }, { 'birdfeather', 3 } } },
    [1205982615]  = { name = 'Condor',             price = 4.5,  loot = { { 'birdfeather', 3 } } },
    [1104697660]  = { name = 'Vulture',            price = 3.0,  loot = { { 'birdfeather', 2 } } },
    [-575340245]  = { name = 'Western Raven',      price = 2.5,  loot = { { 'birdfeather', 2 } } },
    [-164963696]  = { name = 'Seagull',            price = 2.5,  loot = { { 'birdfeather', 2 } } },
    [1265966684]  = { name = 'Pelican',            price = 4.0,  loot = { { 'provision_plump_bird_meat', 1 }, { 'birdfeather', 2 } } },
    [-564099192]  = { name = 'Whooping Crane',     price = 5.0,  loot = { { 'provision_plump_bird_meat', 1 }, { 'birdfeather', 2 } } },
    [386506078]   = { name = 'Common Loon',        price = 5.0,  loot = { { 'provision_plump_bird_meat', 1 }, { 'birdfeather', 2 } } },
    -- Legendary Animals
    [-1149999295] = { name = 'Legendary Beaver',   price = 45.0, loot = { { 'provision_big_game_meat', 3 }, { 'beavertail', 2 } } },
    [-1433814131] = { name = 'Legendary Cougar',   price = 55.0, loot = { { 'provision_big_game_meat', 3 }, { 'provision_cougar_fur', 2 } } },
    [-1307757043] = { name = 'Legendary Coyote',   price = 45.0, loot = { { 'provision_big_game_meat', 2 }, { 'legfoxskin', 1 } } },
    [-1189368951] = { name = 'Legendary Panther',  price = 60.0, loot = { { 'provision_big_game_meat', 3 }, { 'provision_panther_fur', 2 }, { 'provision_panther_eye_legendary', 1 } } },
    [-1392359921] = { name = 'Legendary Wolf',     price = 50.0, loot = { { 'provision_big_game_meat', 3 }, { 'legwolfpelt', 1 }, { 'wolfheart', 2 } } },
}

-- Hunting inventory items bought by the butcher (cash per unit)
Config.SellableItems = {
    -- Raw meats
    provision_mature_venison        = 2.50,
    provision_prime_beef            = 3.00,
    provision_big_game_meat         = 3.75,
    provision_plump_bird_meat       = 2.00,
    aligatormeat                    = 2.75,
    pork                            = 2.00,
    mutton                          = 2.25,
    stringy                         = 1.25,
    herptile                        = 2.00,
    -- Pelts, hides & skins
    provision_deer_hide             = 4.50,
    provision_buck_fur              = 6.00,
    provision_wolf_fur              = 6.50,
    provision_elk_fur               = 7.50,
    provision_alligator_skin        = 8.00,
    provision_cougar_fur            = 11.00,
    provision_panther_fur           = 13.00,
    foxskin                         = 4.00,
    boaskin                         = 4.50,
    wsnakeskin                      = 3.50,
    legwolfpelt                     = 24.00,
    legfoxskin                      = 20.00,
    -- Horns, antlers, claws, feathers & organs
    provision_bear_claw             = 6.00,
    provision_buck_antlers          = 5.50,
    provision_moose_antler          = 8.50,
    provision_panther_eye_legendary = 28.00,
    birdfeather                     = 1.25,
    bisonhorn                       = 5.00,
    bullhorn                        = 4.00,
    oxhorn                          = 3.50,
    ramhorn                         = 4.00,
    elkantler                       = 5.50,
    pronghornh                      = 3.75,
    beavertail                      = 4.00,
    deerheart                       = 2.50,
    chickenheart                    = 1.50,
    wolfheart                       = 4.50,
    wolftooth                       = 3.00,
    wool                            = 2.00,
    porkfat                         = 1.75,
    duckfat                         = 2.00,
    legbisonhorn                    = 22.00,
    legelkantler                    = 22.00,
    legendbuckantler                = 22.00,
    legmooseantler                  = 24.00,
    legramhorn                      = 20.00,
    -- Small critters & birds
    rat_c                           = 1.25,
    squirrel_grey_c                 = 1.75,
    squirrel_red_c                  = 1.75,
    squirrel_black_c                = 2.00,
    chipmunk_c                      = 1.75,
    frogbull_c                      = 1.50,
    toad_c                          = 1.50,
    crab_c                          = 2.00,
    crawfish_c                      = 2.00,
    crow_c                          = 1.75,
    pigeon_c                        = 1.75,
    robin_c                         = 2.00,
    bluejay_c                       = 2.00,
    cardinal_c                      = 2.25,
    songbird_c                      = 2.00,
    sparrow0_c                      = 1.75,
    bat_c                           = 2.00,
    woodpeck01_c                    = 2.25,
    oriole_c                        = 2.25,
    cedarwaxwing_c                  = 2.25,
}
