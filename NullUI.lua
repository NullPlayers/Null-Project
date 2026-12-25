--[[
    NullUI  v1.1.0
    Roblox UI library (Delta friendly) - styled 1:1 after the popup template
    (Panel 24 / Field 17 / Border 44, UICorner 12-8-7-6, BuilderSans, Quart Out tweens).
    Docs + examples: see NullUI_Example.lua

    v1.0.2:
      - Window close (X) now has a real animation (fade + scale + slide, ~0.28s, ease-in)
      - Minimize (-) uses the same animation, floating open button pops in/out
      - Notify slides in from the right, fades in, and older toasts glide up smoothly;
        exit slides out + collapses so the other toasts glide down smoothly

    v1.3.0:
      - NEW  Language selector (top right, next to minimize): Indonesia / English / Espanol / Vietnam,
             each with its flag. ALL text switches language: library texts, tab / element names,
             dropdown options, slider suffix, placeholders, notifications, ...
             * built-in dictionary (id / en / es / vi) + your own:
               Library:AddTranslations({["Speed"] = {id = "Kecepatan", en = "Speed", es = "Velocidad", vi = "Tốc độ"}})
             * text that is not in a dictionary is translated online (Google) once and cached in workspace/NullUI/
               (turn off: Library:SetAutoTranslate(false))
             * first language = saved choice > Roblox language of the player > English
             * Library:SetLanguage("id"), Library:GetLanguage(), Library:Translate(text), Library.OnLanguageChanged
             * CreateWindow({Language = "es", LanguageSelector = false, TranslateTitle = true})
             * keep a text as it is: give the instance the attribute NoTr
             * es / vi use BuilderSans (NullSans has no accents): Library.DiacriticFallback = false to disable

    v1.2.0:
      - NEW  Custom font "NullSans" Regular + Medium (TTF from GitHub). Downloaded once, cached in workspace/NullUI/,
             falls back to BuilderSans if the executor can't do writefile / getcustomasset.
             Turn off with  getgenv().NullUICustomFont = false  before loading.
      - NEW  Library:SetTransparency(0.1) / Library:GetTransparency() and
             Window:SetTransparency(0.1) / CreateWindow({Transparency = 0.1})
             (transparency of the window panel, 0 = solid, max 0.9)

    v1.1.0:
      - NEW  Tab:CreateVideo (+ VideoOptions): URL / YouTube / rbxassetid / local file, play / pause,
             seek + skip, clip ranges (DurationTime), sound on/off + volume, loop, progress bar
      - NEW  Tab:CreateInput (TextBox), Tab:CreateKeybind, Tab:CreateSection, Tab:CreateDivider
      - FIX  window + floating button can no longer be dragged off-screen (also re-clamped when the
             screen size changes)
      - FIX  elements created while the window is minimized now fade in with everything else
      - Built-in credits (About tab + toast) are still on by default; turn them off with
        CreateWindow({Credits = false})
]]

local Players = game:GetService("Players")
local TweenService = game:GetService("TweenService")
local UserInputService = game:GetService("UserInputService")
local RunService = game:GetService("RunService")
local HttpService = game:GetService("HttpService")

local player = Players.LocalPlayer
local env = (getgenv and getgenv()) or _G

if env.NullUI and type(env.NullUI.Destroy) == "function" then
    pcall(function()
        env.NullUI:Destroy()
    end)
end

-- Lucide icon table (name -> rbxassetid)
local Icons = (function()
return {
    ["CD"] = "rbxassetid://7734110220",
    ["activity"] = "rbxassetid://7733655755",
    ["airplay"] = "rbxassetid://7733655834",
    ["alarm-check"] = "rbxassetid://7733655912",
    ["alarm-clock-off"] = "rbxassetid://7733656003",
    ["alarm-clock"] = "rbxassetid://7733656100",
    ["alarm-minus"] = "rbxassetid://7733656164",
    ["alarm-plus"] = "rbxassetid://7733658066",
    ["album"] = "rbxassetid://7733658133",
    ["alert-circle"] = "rbxassetid://7733658271",
    ["alert-octagon"] = "rbxassetid://7733658335",
    ["alert-triangle"] = "rbxassetid://7733658504",
    ["align-center-horizontal"] = "rbxassetid://8997380477",
    ["align-center-vertical"] = "rbxassetid://8997380737",
    ["align-center"] = "rbxassetid://7733909776",
    ["align-end-horizontal"] = "rbxassetid://8997380820",
    ["align-end-vertical"] = "rbxassetid://8997380907",
    ["align-horizonal-distribute-center"] = "rbxassetid://8997381028",
    ["align-horizonal-distribute-end"] = "rbxassetid://8997381144",
    ["align-horizonal-distribute-start"] = "rbxassetid://8997381290",
    ["align-horizontal-justify-center"] = "rbxassetid://8997381461",
    ["align-horizontal-justify-end"] = "rbxassetid://8997381549",
    ["align-horizontal-justify-start"] = "rbxassetid://8997381652",
    ["align-horizontal-space-around"] = "rbxassetid://8997381738",
    ["align-horizontal-space-between"] = "rbxassetid://8997381854",
    ["align-justify"] = "rbxassetid://7733661326",
    ["align-left"] = "rbxassetid://7733911357",
    ["align-right"] = "rbxassetid://7733663582",
    ["align-start-horizontal"] = "rbxassetid://8997381965",
    ["align-start-vertical"] = "rbxassetid://8997382085",
    ["align-vertical-distribute-center"] = "rbxassetid://8997382212",
    ["align-vertical-distribute-end"] = "rbxassetid://8997382326",
    ["align-vertical-distribute-start"] = "rbxassetid://8997382428",
    ["align-vertical-justify-center"] = "rbxassetid://8997382502",
    ["align-vertical-justify-end"] = "rbxassetid://8997382584",
    ["align-vertical-justify-start"] = "rbxassetid://8997382639",
    ["align-vertical-space-around"] = "rbxassetid://8997382708",
    ["align-vertical-space-between"] = "rbxassetid://8997382793",
    ["anchor"] = "rbxassetid://7733911490",
    ["aperture"] = "rbxassetid://7733666258",
    ["archive"] = "rbxassetid://7733911621",
    ["arrow-big-down"] = "rbxassetid://7733668653",
    ["arrow-big-left"] = "rbxassetid://7733911731",
    ["arrow-big-right"] = "rbxassetid://7733671493",
    ["arrow-big-up"] = "rbxassetid://7733671663",
    ["arrow-down-circle"] = "rbxassetid://7733671763",
    ["arrow-down-left"] = "rbxassetid://7733672282",
    ["arrow-down-right"] = "rbxassetid://7733672831",
    ["arrow-down"] = "rbxassetid://7733672933",
    ["arrow-left-circle"] = "rbxassetid://7733673056",
    ["arrow-left-right"] = "rbxassetid://8997382869",
    ["arrow-left"] = "rbxassetid://7733673136",
    ["arrow-right-circle"] = "rbxassetid://7733673229",
    ["arrow-right"] = "rbxassetid://7733673345",
    ["arrow-up-circle"] = "rbxassetid://7733673466",
    ["arrow-up-left"] = "rbxassetid://7733673539",
    ["arrow-up-right"] = "rbxassetid://7733673646",
    ["arrow-up"] = "rbxassetid://7733673717",
    ["asterisk"] = "rbxassetid://7733673800",
    ["at-sign"] = "rbxassetid://7733673907",
    ["award"] = "rbxassetid://7733673987",
    ["axe"] = "rbxassetid://7733674079",
    ["banknote"] = "rbxassetid://7733674153",
    ["bar-chart-2"] = "rbxassetid://7733674239",
    ["bar-chart"] = "rbxassetid://7733674319",
    ["battery-charging"] = "rbxassetid://7733674402",
    ["battery-full"] = "rbxassetid://7733674503",
    ["battery-low"] = "rbxassetid://7733674589",
    ["battery-medium"] = "rbxassetid://7733674731",
    ["battery"] = "rbxassetid://7733674820",
    ["beaker"] = "rbxassetid://7733674922",
    ["bell-minus"] = "rbxassetid://7733675028",
    ["bell-off"] = "rbxassetid://7733675107",
    ["bell-plus"] = "rbxassetid://7733675181",
    ["bell-ring"] = "rbxassetid://7733675275",
    ["bell"] = "rbxassetid://7733911828",
    ["bike"] = "rbxassetid://7733678330",
    ["binary"] = "rbxassetid://7733678388",
    ["bluetooth-connected"] = "rbxassetid://7734110952",
    ["bluetooth-off"] = "rbxassetid://7733914252",
    ["bluetooth-searching"] = "rbxassetid://7733914320",
    ["bluetooth"] = "rbxassetid://7733687147",
    ["bold"] = "rbxassetid://7733687211",
    ["book-open"] = "rbxassetid://7733687281",
    ["book"] = "rbxassetid://7733914390",
    ["bookmark-minus"] = "rbxassetid://7733689754",
    ["bookmark-plus"] = "rbxassetid://7734111084",
    ["bookmark"] = "rbxassetid://7733692043",
    ["bot"] = "rbxassetid://7733916988",
    ["box-select"] = "rbxassetid://7733696665",
    ["box"] = "rbxassetid://7733917120",
    ["briefcase"] = "rbxassetid://7733919017",
    ["brush"] = "rbxassetid://7733701455",
    ["bug"] = "rbxassetid://7733701545",
    ["building"] = "rbxassetid://7733701625",
    ["bus"] = "rbxassetid://7733701715",
    ["calculator"] = "rbxassetid://7733919105",
    ["calendar"] = "rbxassetid://7733919198",
    ["camera-off"] = "rbxassetid://7733919260",
    ["camera"] = "rbxassetid://7733708692",
    ["car"] = "rbxassetid://7733708835",
    ["carrot"] = "rbxassetid://8997382987",
    ["cast"] = "rbxassetid://7733919326",
    ["charge"] = "rbxassetid://8997383136",
    ["check-circle-2"] = "rbxassetid://7733710700",
    ["check-circle"] = "rbxassetid://7733919427",
    ["check-square"] = "rbxassetid://7733919526",
    ["check"] = "rbxassetid://7733715400",
    ["chevron-down"] = "rbxassetid://7733717447",
    ["chevron-first"] = "rbxassetid://8997383275",
    ["chevron-last"] = "rbxassetid://8997383390",
    ["chevron-left"] = "rbxassetid://7733717651",
    ["chevron-right"] = "rbxassetid://7733717755",
    ["chevron-up"] = "rbxassetid://7733919605",
    ["chevrons-down-up"] = "rbxassetid://7733720483",
    ["chevrons-down"] = "rbxassetid://7733720604",
    ["chevrons-left"] = "rbxassetid://7733720701",
    ["chevrons-right"] = "rbxassetid://7733919682",
    ["chevrons-up-down"] = "rbxassetid://7733723321",
    ["chevrons-up"] = "rbxassetid://7733723433",
    ["chrome"] = "rbxassetid://7733919783",
    ["circle-slashed"] = "rbxassetid://8997383530",
    ["circle"] = "rbxassetid://7733919881",
    ["clipboard-check"] = "rbxassetid://7733919947",
    ["clipboard-copy"] = "rbxassetid://7733920037",
    ["clipboard-list"] = "rbxassetid://7733920117",
    ["clipboard-x"] = "rbxassetid://7733734668",
    ["clipboard"] = "rbxassetid://7733734762",
    ["clock-1"] = "rbxassetid://8997383694",
    ["clock-10"] = "rbxassetid://8997383876",
    ["clock-11"] = "rbxassetid://8997384034",
    ["clock-12"] = "rbxassetid://8997384150",
    ["clock-2"] = "rbxassetid://8997384295",
    ["clock-3"] = "rbxassetid://8997384456",
    ["clock-4"] = "rbxassetid://8997384603",
    ["clock-5"] = "rbxassetid://8997384798",
    ["clock-6"] = "rbxassetid://8997384977",
    ["clock-7"] = "rbxassetid://8997385147",
    ["clock-8"] = "rbxassetid://8997385352",
    ["clock-9"] = "rbxassetid://8997385485",
    ["clock"] = "rbxassetid://7733734848",
    ["cloud-drizzle"] = "rbxassetid://7733920226",
    ["cloud-fog"] = "rbxassetid://7733920317",
    ["cloud-hail"] = "rbxassetid://7733920444",
    ["cloud-lightning"] = "rbxassetid://7733741741",
    ["cloud-moon"] = "rbxassetid://7733920519",
    ["cloud-off"] = "rbxassetid://7733745572",
    ["cloud-rain-wind"] = "rbxassetid://7733746456",
    ["cloud-rain"] = "rbxassetid://7733746651",
    ["cloud-snow"] = "rbxassetid://7733746798",
    ["cloud-sun"] = "rbxassetid://7733746880",
    ["cloud"] = "rbxassetid://7733746980",
    ["cloudy"] = "rbxassetid://7733747106",
    ["clover"] = "rbxassetid://7733747233",
    ["code-2"] = "rbxassetid://7733920644",
    ["code"] = "rbxassetid://7733749837",
    ["codepen"] = "rbxassetid://7733920768",
    ["codesandbox"] = "rbxassetid://7733752575",
    ["coffee"] = "rbxassetid://7733752630",
    ["coins"] = "rbxassetid://7743866529",
    ["columns"] = "rbxassetid://7733757178",
    ["command"] = "rbxassetid://7733924046",
    ["compass"] = "rbxassetid://7733924216",
    ["contact"] = "rbxassetid://7743866666",
    ["contrast"] = "rbxassetid://7733764005",
    ["cookie"] = "rbxassetid://8997385628",
    ["copy"] = "rbxassetid://7733764083",
    ["copyleft"] = "rbxassetid://7733764196",
    ["copyright"] = "rbxassetid://7733764275",
    ["corner-down-left"] = "rbxassetid://7733764327",
    ["corner-down-right"] = "rbxassetid://7733764385",
    ["corner-left-down"] = "rbxassetid://7733764448",
    ["corner-left-up"] = "rbxassetid://7733764536",
    ["corner-right-down"] = "rbxassetid://7733764605",
    ["corner-right-up"] = "rbxassetid://7733764680",
    ["corner-up-left"] = "rbxassetid://7733764800",
    ["corner-up-right"] = "rbxassetid://7733764915",
    ["cpu"] = "rbxassetid://7733765045",
    ["crop"] = "rbxassetid://7733765140",
    ["cross"] = "rbxassetid://7733765224",
    ["crosshair"] = "rbxassetid://7733765307",
    ["crown"] = "rbxassetid://7733765398",
    ["currency"] = "rbxassetid://7733765592",
    ["database"] = "rbxassetid://7743866778",
    ["delete"] = "rbxassetid://7733768142",
    ["divide-circle"] = "rbxassetid://7733769152",
    ["divide-square"] = "rbxassetid://7733769261",
    ["divide"] = "rbxassetid://7733769365",
    ["dollar-sign"] = "rbxassetid://7733770599",
    ["download-cloud"] = "rbxassetid://7733770689",
    ["download"] = "rbxassetid://7733770755",
    ["dribbble"] = "rbxassetid://7733770843",
    ["droplet"] = "rbxassetid://7733770982",
    ["droplets"] = "rbxassetid://7733771078",
    ["drumstick"] = "rbxassetid://8997385789",
    ["edit-2"] = "rbxassetid://7733771217",
    ["edit-3"] = "rbxassetid://7733771361",
    ["edit"] = "rbxassetid://7733771472",
    ["egg"] = "rbxassetid://8997385940",
    ["electricity-off"] = "rbxassetid://7733771563",
    ["electricity"] = "rbxassetid://7733771628",
    ["equal-not"] = "rbxassetid://7733771726",
    ["equal"] = "rbxassetid://7733771811",
    ["euro"] = "rbxassetid://7733771891",
    ["expand"] = "rbxassetid://7733771982",
    ["external-link"] = "rbxassetid://7743866903",
    ["eye-off"] = "rbxassetid://7733774495",
    ["eye"] = "rbxassetid://7733774602",
    ["fast-forward"] = "rbxassetid://7743867090",
    ["feather"] = "rbxassetid://7733777166",
    ["figma"] = "rbxassetid://7743867310",
    ["file-check-2"] = "rbxassetid://7733779610",
    ["file-check"] = "rbxassetid://7733779668",
    ["file-code"] = "rbxassetid://7733779730",
    ["file-digit"] = "rbxassetid://7733935829",
    ["file-input"] = "rbxassetid://7733935917",
    ["file-minus-2"] = "rbxassetid://7733936010",
    ["file-minus"] = "rbxassetid://7733936115",
    ["file-output"] = "rbxassetid://7733788742",
    ["file-plus-2"] = "rbxassetid://7733788816",
    ["file-plus"] = "rbxassetid://7733788885",
    ["file-search"] = "rbxassetid://7733788966",
    ["file-text"] = "rbxassetid://7733789088",
    ["file-x-2"] = "rbxassetid://7743867554",
    ["file-x"] = "rbxassetid://7733938136",
    ["file"] = "rbxassetid://7733793319",
    ["files"] = "rbxassetid://7743867811",
    ["film"] = "rbxassetid://7733942579",
    ["filter"] = "rbxassetid://7733798407",
    ["flag-triangle-left"] = "rbxassetid://7733798509",
    ["flag-triangle-right"] = "rbxassetid://7733798634",
    ["flag"] = "rbxassetid://7733798691",
    ["flame"] = "rbxassetid://7733798747",
    ["flashlight-off"] = "rbxassetid://7733798799",
    ["flashlight"] = "rbxassetid://7733798851",
    ["flask-conical"] = "rbxassetid://7733798901",
    ["flask-round"] = "rbxassetid://7733798957",
    ["folder-minus"] = "rbxassetid://7733799022",
    ["folder-open"] = "rbxassetid://8997386062",
    ["folder-plus"] = "rbxassetid://7733799092",
    ["folder"] = "rbxassetid://7733799185",
    ["form-input"] = "rbxassetid://7733799275",
    ["forward"] = "rbxassetid://7733799371",
    ["framer"] = "rbxassetid://7733799486",
    ["frown"] = "rbxassetid://7733799591",
    ["function-square"] = "rbxassetid://7733799682",
    ["gamepad-2"] = "rbxassetid://7733799795",
    ["gamepad"] = "rbxassetid://7733799901",
    ["gauge"] = "rbxassetid://7733799969",
    ["gavel"] = "rbxassetid://7733800044",
    ["gem"] = "rbxassetid://7733942651",
    ["ghost"] = "rbxassetid://7743868000",
    ["gift-card"] = "rbxassetid://7733945018",
    ["gift"] = "rbxassetid://7733946818",
    ["git-branch-plus"] = "rbxassetid://7743868200",
    ["git-branch"] = "rbxassetid://7733949149",
    ["git-commit"] = "rbxassetid://7743868360",
    ["git-merge"] = "rbxassetid://7733952195",
    ["git-pull-request"] = "rbxassetid://7733952287",
    ["github"] = "rbxassetid://7733954058",
    ["gitlab"] = "rbxassetid://7733954246",
    ["glasses"] = "rbxassetid://7733954403",
    ["globe-2"] = "rbxassetid://7733954611",
    ["globe"] = "rbxassetid://7733954760",
    ["grab"] = "rbxassetid://7733954884",
    ["graduation-cap"] = "rbxassetid://7733955058",
    ["grid"] = "rbxassetid://7733955179",
    ["grip-horizontal"] = "rbxassetid://7733955302",
    ["grip-vertical"] = "rbxassetid://7733955410",
    ["hammer"] = "rbxassetid://7733955511",
    ["hand-metal"] = "rbxassetid://7733955664",
    ["hand"] = "rbxassetid://7733955740",
    ["hard-drive"] = "rbxassetid://7733955793",
    ["hard-hat"] = "rbxassetid://7733955850",
    ["hash"] = "rbxassetid://7733955906",
    ["haze"] = "rbxassetid://7733955969",
    ["headphones"] = "rbxassetid://7733956063",
    ["heart"] = "rbxassetid://7733956134",
    ["help-circle"] = "rbxassetid://7733956210",
    ["hexagon"] = "rbxassetid://7743868527",
    ["highlighter"] = "rbxassetid://7743868648",
    ["history"] = "rbxassetid://7733960880",
    ["home"] = "rbxassetid://7733960981",
    ["image-minus"] = "rbxassetid://7733963797",
    ["image-off"] = "rbxassetid://7733963907",
    ["image-plus"] = "rbxassetid://7733964016",
    ["image"] = "rbxassetid://7733964126",
    ["import"] = "rbxassetid://7733964240",
    ["inbox"] = "rbxassetid://7733964370",
    ["indent"] = "rbxassetid://7733964452",
    ["indian-rupee"] = "rbxassetid://7733964536",
    ["infinity"] = "rbxassetid://7733964640",
    ["info"] = "rbxassetid://7733964719",
    ["inspect"] = "rbxassetid://7733964808",
    ["italic"] = "rbxassetid://7733964917",
    ["jersey-pound"] = "rbxassetid://7733965029",
    ["key"] = "rbxassetid://7733965118",
    ["landmark"] = "rbxassetid://7733965184",
    ["languages"] = "rbxassetid://7733965249",
    ["laptop-2"] = "rbxassetid://7733965313",
    ["laptop"] = "rbxassetid://7733965386",
    ["lasso-select"] = "rbxassetid://7743868832",
    ["lasso"] = "rbxassetid://7733967892",
    ["layers"] = "rbxassetid://7743868936",
    ["layout-dashboard"] = "rbxassetid://7733970318",
    ["layout-grid"] = "rbxassetid://7733970390",
    ["layout-list"] = "rbxassetid://7733970442",
    ["layout-template"] = "rbxassetid://7733970494",
    ["layout"] = "rbxassetid://7733970543",
    ["library"] = "rbxassetid://7743869054",
    ["life-buoy"] = "rbxassetid://7733973479",
    ["lightbulb-off"] = "rbxassetid://7733975123",
    ["lightbulb"] = "rbxassetid://7733975185",
    ["link-2-off"] = "rbxassetid://7733975283",
    ["link-2"] = "rbxassetid://7743869163",
    ["link"] = "rbxassetid://7733978098",
    ["list-checks"] = "rbxassetid://7743869317",
    ["list-minus"] = "rbxassetid://7733980795",
    ["list-ordered"] = "rbxassetid://7743869411",
    ["list-plus"] = "rbxassetid://7733984995",
    ["list-x"] = "rbxassetid://7743869517",
    ["list"] = "rbxassetid://7743869612",
    ["loader-2"] = "rbxassetid://7733989869",
    ["loader"] = "rbxassetid://7733992358",
    ["locate-fixed"] = "rbxassetid://7733992424",
    ["locate"] = "rbxassetid://7733992469",
    ["lock"] = "rbxassetid://7733992528",
    ["log-in"] = "rbxassetid://7733992604",
    ["log-out"] = "rbxassetid://7733992677",
    ["mail"] = "rbxassetid://7733992732",
    ["map-pin"] = "rbxassetid://7733992789",
    ["map"] = "rbxassetid://7733992829",
    ["maximize-2"] = "rbxassetid://7733992901",
    ["maximize"] = "rbxassetid://7733992982",
    ["megaphone"] = "rbxassetid://7733993049",
    ["meh"] = "rbxassetid://7733993147",
    ["menu"] = "rbxassetid://7733993211",
    ["message-circle"] = "rbxassetid://7733993311",
    ["message-square"] = "rbxassetid://7733993369",
    ["mic-off"] = "rbxassetid://7743869714",
    ["mic"] = "rbxassetid://7743869805",
    ["minimize-2"] = "rbxassetid://7733997870",
    ["minimize"] = "rbxassetid://7733997941",
    ["minus-circle"] = "rbxassetid://7733998053",
    ["minus-square"] = "rbxassetid://7743869899",
    ["minus"] = "rbxassetid://7734000129",
    ["monitor-off"] = "rbxassetid://7734000184",
    ["monitor-speaker"] = "rbxassetid://7743869988",
    ["monitor"] = "rbxassetid://7734002839",
    ["moon"] = "rbxassetid://7743870134",
    ["more-horizontal"] = "rbxassetid://7734006080",
    ["more-vertical"] = "rbxassetid://7734006187",
    ["mountain-snow"] = "rbxassetid://7743870286",
    ["mountain"] = "rbxassetid://7734008868",
    ["mouse-pointer-2"] = "rbxassetid://7734010405",
    ["mouse-pointer-click"] = "rbxassetid://7734010488",
    ["mouse-pointer"] = "rbxassetid://7743870392",
    ["move-diagonal-2"] = "rbxassetid://7734013178",
    ["move-diagonal"] = "rbxassetid://7743870505",
    ["move-horizontal"] = "rbxassetid://7734016210",
    ["move-vertical"] = "rbxassetid://7743870608",
    ["move"] = "rbxassetid://7743870731",
    ["music"] = "rbxassetid://7734020554",
    ["navigation-2"] = "rbxassetid://7734020942",
    ["navigation"] = "rbxassetid://7734020989",
    ["network"] = "rbxassetid://7734021047",
    ["no_entry"] = "rbxassetid://7734021118",
    ["octagon"] = "rbxassetid://7734021165",
    ["on-charge"] = "rbxassetid://7734021231",
    ["option"] = "rbxassetid://7734021300",
    ["outdent"] = "rbxassetid://7734021384",
    ["package-check"] = "rbxassetid://8997386143",
    ["package-minus"] = "rbxassetid://8997386266",
    ["package-plus"] = "rbxassetid://8997386355",
    ["package-search"] = "rbxassetid://8997386448",
    ["package-x"] = "rbxassetid://8997386545",
    ["package"] = "rbxassetid://7734021469",
    ["palette"] = "rbxassetid://7734021595",
    ["paperclip"] = "rbxassetid://7734021680",
    ["pause-circle"] = "rbxassetid://7734021767",
    ["pause-octagon"] = "rbxassetid://7734021827",
    ["pause"] = "rbxassetid://7734021897",
    ["pen-tool"] = "rbxassetid://7734022041",
    ["pencil"] = "rbxassetid://7734022107",
    ["percent"] = "rbxassetid://7743870852",
    ["person-standing"] = "rbxassetid://7743871002",
    ["phone-call"] = "rbxassetid://7734027264",
    ["phone-forwarded"] = "rbxassetid://7734027345",
    ["phone-incoming"] = "rbxassetid://7743871120",
    ["phone-missed"] = "rbxassetid://7734029465",
    ["phone-off"] = "rbxassetid://7734029534",
    ["phone-outgoing"] = "rbxassetid://7743871253",
    ["phone"] = "rbxassetid://7734032056",
    ["pie-chart"] = "rbxassetid://7734034378",
    ["piggy-bank"] = "rbxassetid://7734034513",
    ["pin"] = "rbxassetid://8997386648",
    ["pipette"] = "rbxassetid://7743871384",
    ["plane"] = "rbxassetid://7734037723",
    ["play-circle"] = "rbxassetid://7734037784",
    ["play"] = "rbxassetid://7743871480",
    ["plus-circle"] = "rbxassetid://7734040271",
    ["plus-square"] = "rbxassetid://7734040369",
    ["plus"] = "rbxassetid://7734042071",
    ["pocket"] = "rbxassetid://7734042139",
    ["podcast"] = "rbxassetid://7734042234",
    ["pointer"] = "rbxassetid://7734042307",
    ["pound-sterling"] = "rbxassetid://7734042354",
    ["power-off"] = "rbxassetid://7734042423",
    ["power"] = "rbxassetid://7734042493",
    ["printer"] = "rbxassetid://7734042580",
    ["qr-code"] = "rbxassetid://7743871575",
    ["quote"] = "rbxassetid://7734045100",
    ["radio-receiver"] = "rbxassetid://7734045155",
    ["radio"] = "rbxassetid://7743871662",
    ["redo"] = "rbxassetid://7743871739",
    ["refresh-ccw"] = "rbxassetid://7734050715",
    ["refresh-cw"] = "rbxassetid://7734051052",
    ["regex"] = "rbxassetid://7734051188",
    ["repeat-1"] = "rbxassetid://7734051342",
    ["repeat"] = "rbxassetid://7734051454",
    ["reply-all"] = "rbxassetid://7734051524",
    ["reply"] = "rbxassetid://7734051594",
    ["rewind"] = "rbxassetid://7734051670",
    ["rocking-chair"] = "rbxassetid://7734051769",
    ["rotate-ccw"] = "rbxassetid://7734051861",
    ["rotate-cw"] = "rbxassetid://7734051957",
    ["rss"] = "rbxassetid://7734052075",
    ["ruler"] = "rbxassetid://7734052157",
    ["russian-ruble"] = "rbxassetid://7734052248",
    ["save"] = "rbxassetid://7734052335",
    ["scale"] = "rbxassetid://7734052454",
    ["scan-line"] = "rbxassetid://8997386772",
    ["scan"] = "rbxassetid://8997386861",
    ["scissors"] = "rbxassetid://7734052570",
    ["screen-share-off"] = "rbxassetid://7734052653",
    ["screen-share"] = "rbxassetid://7734052814",
    ["search"] = "rbxassetid://7734052925",
    ["send"] = "rbxassetid://7734053039",
    ["separator-horizontal"] = "rbxassetid://7734053146",
    ["separator-vertical"] = "rbxassetid://7734053213",
    ["server-crash"] = "rbxassetid://7734053281",
    ["server-off"] = "rbxassetid://7734053361",
    ["server"] = "rbxassetid://7734053426",
    ["settings-2"] = "rbxassetid://8997386997",
    ["settings"] = "rbxassetid://7734053495",
    ["share-2"] = "rbxassetid://7734053595",
    ["share"] = "rbxassetid://7734053697",
    ["sheet"] = "rbxassetid://7743871876",
    ["shield-alert"] = "rbxassetid://7734056326",
    ["shield-check"] = "rbxassetid://7734056411",
    ["shield-close"] = "rbxassetid://7734056470",
    ["shield-off"] = "rbxassetid://7734056540",
    ["shield"] = "rbxassetid://7734056608",
    ["shirt"] = "rbxassetid://7734056672",
    ["shopping-bag"] = "rbxassetid://7734056747",
    ["shopping-cart"] = "rbxassetid://7734056813",
    ["shovel"] = "rbxassetid://7734056878",
    ["shrink"] = "rbxassetid://7734056971",
    ["shuffle"] = "rbxassetid://7734057059",
    ["sidebar-close"] = "rbxassetid://7734058092",
    ["sidebar-open"] = "rbxassetid://7734058165",
    ["sidebar"] = "rbxassetid://7734058260",
    ["sigma"] = "rbxassetid://7734058345",
    ["signal-high"] = "rbxassetid://8997387110",
    ["signal-low"] = "rbxassetid://8997387189",
    ["signal-medium"] = "rbxassetid://8997387319",
    ["signal-zero"] = "rbxassetid://8997387434",
    ["signal"] = "rbxassetid://8997387546",
    ["skip-back"] = "rbxassetid://7734058404",
    ["skip-forward"] = "rbxassetid://7734058495",
    ["skull"] = "rbxassetid://7734058599",
    ["slash"] = "rbxassetid://8997387644",
    ["sliders"] = "rbxassetid://7734058803",
    ["smartphone-charging"] = "rbxassetid://7734058894",
    ["smartphone"] = "rbxassetid://7734058979",
    ["smile"] = "rbxassetid://7734059095",
    ["snowflake"] = "rbxassetid://7734059180",
    ["sort-asc"] = "rbxassetid://7734060715",
    ["sort-desc"] = "rbxassetid://7743871973",
    ["speaker"] = "rbxassetid://7734063416",
    ["sprout"] = "rbxassetid://7743872071",
    ["square"] = "rbxassetid://7743872181",
    ["star-half"] = "rbxassetid://7734068258",
    ["star"] = "rbxassetid://7734068321",
    ["stop-circle"] = "rbxassetid://7734068379",
    ["stretch-horizontal"] = "rbxassetid://8997387754",
    ["stretch-vertical"] = "rbxassetid://8997387862",
    ["strikethrough"] = "rbxassetid://7734068425",
    ["subscript"] = "rbxassetid://8997387937",
    ["sun"] = "rbxassetid://7734068495",
    ["sunrise"] = "rbxassetid://7743872365",
    ["sunset"] = "rbxassetid://7734070982",
    ["superscript"] = "rbxassetid://8997388036",
    ["swiss-franc"] = "rbxassetid://7734071038",
    ["switch-camera"] = "rbxassetid://7743872492",
    ["table"] = "rbxassetid://7734073253",
    ["tablet"] = "rbxassetid://7743872620",
    ["tag"] = "rbxassetid://7734075797",
    ["target"] = "rbxassetid://7743872758",
    ["tent"] = "rbxassetid://7734078943",
    ["terminal-square"] = "rbxassetid://7734079055",
    ["terminal"] = "rbxassetid://7743872929",
    ["text-cursor-input"] = "rbxassetid://8997388094",
    ["text-cursor"] = "rbxassetid://8997388195",
    ["thermometer-snowflake"] = "rbxassetid://7743873074",
    ["thermometer-sun"] = "rbxassetid://7734084018",
    ["thermometer"] = "rbxassetid://7734084149",
    ["thumbs-down"] = "rbxassetid://7734084236",
    ["thumbs-up"] = "rbxassetid://7743873212",
    ["ticket"] = "rbxassetid://7734086558",
    ["timer-off"] = "rbxassetid://8997388325",
    ["timer-reset"] = "rbxassetid://7743873336",
    ["timer"] = "rbxassetid://7743873443",
    ["toggle-left"] = "rbxassetid://7734091286",
    ["toggle-right"] = "rbxassetid://7743873539",
    ["tornado"] = "rbxassetid://7743873633",
    ["trash-2"] = "rbxassetid://7743873772",
    ["trash"] = "rbxassetid://7743873871",
    ["trello"] = "rbxassetid://7743873996",
    ["trending-down"] = "rbxassetid://7743874143",
    ["trending-up"] = "rbxassetid://7743874262",
    ["triangle"] = "rbxassetid://7743874367",
    ["truck"] = "rbxassetid://7743874482",
    ["tv-2"] = "rbxassetid://7743874599",
    ["tv"] = "rbxassetid://7743874674",
    ["type"] = "rbxassetid://7743874740",
    ["umbrella"] = "rbxassetid://7743874820",
    ["underline"] = "rbxassetid://7743874904",
    ["undo"] = "rbxassetid://7743874974",
    ["unlink-2"] = "rbxassetid://7743875069",
    ["unlink"] = "rbxassetid://7743875149",
    ["unlock"] = "rbxassetid://7743875263",
    ["upload-cloud"] = "rbxassetid://7743875358",
    ["upload"] = "rbxassetid://7743875428",
    ["user-check"] = "rbxassetid://7743875503",
    ["user-minus"] = "rbxassetid://7743875629",
    ["user-plus"] = "rbxassetid://7743875759",
    ["user-x"] = "rbxassetid://7743875879",
    ["user"] = "rbxassetid://7743875962",
    ["users"] = "rbxassetid://7743876054",
    ["verified"] = "rbxassetid://7743876142",
    ["vibrate"] = "rbxassetid://7743876302",
    ["video-off"] = "rbxassetid://7743876466",
    ["video"] = "rbxassetid://7743876610",
    ["view"] = "rbxassetid://7743876754",
    ["voicemail"] = "rbxassetid://7743876916",
    ["volume-1"] = "rbxassetid://7743877081",
    ["volume-2"] = "rbxassetid://7743877250",
    ["volume-x"] = "rbxassetid://7743877381",
    ["volume"] = "rbxassetid://7743877487",
    ["wallet"] = "rbxassetid://7743877573",
    ["wand"] = "rbxassetid://8997388430",
    ["watch"] = "rbxassetid://7743877668",
    ["webcam"] = "rbxassetid://7743877896",
    ["wifi-off"] = "rbxassetid://7743878056",
    ["wifi"] = "rbxassetid://7743878148",
    ["wind"] = "rbxassetid://7743878264",
    ["wrap-text"] = "rbxassetid://8997388548",
    ["wrench"] = "rbxassetid://7743878358",
    ["x-circle"] = "rbxassetid://7743878496",
    ["x-octagon"] = "rbxassetid://7743878618",
    ["x-square"] = "rbxassetid://7743878737",
    ["x"] = "rbxassetid://7743878857",
    ["zoom-in"] = "rbxassetid://7743878977",
    ["zoom-out"] = "rbxassetid://7743879082",
    ["sword"] = "rbxassetid://7733674079",
}

end)()

-- ============================================================
--  Helpers
-- ============================================================
local function rgb(r, g, b)
    return Color3.fromRGB(r, g, b)
end

local FONT_PATH = "rbxasset://fonts/families/BuilderSans.json"
local FONT_BASE = env.NullUIFontBase or "https://raw.githubusercontent.com/NullPlayers/Null-Project/main/"
local FONT_FILES = {Regular = "NullSans-Regular.ttf", Medium = "NullSans-Medium.ttf"}
local FONT_DIR = "NullUI"

-- downloads the TTF once, builds a font family json around it and returns the family asset (or nil)
local function loadCustomFont()
    if env.NullUICustomFont == false then
        return nil
    end
    local getAsset = getcustomasset or getsynasset
    if not (writefile and isfile and readfile and getAsset) then
        return nil
    end
    local ok, family = pcall(function()
        if makefolder and isfolder and not isfolder(FONT_DIR) then
            makefolder(FONT_DIR)
        end
        local function validTtf(data)
            -- real TTF starts with 00 01 00 00 ("true" / "OTTO" are fine too); a GitHub html page is not
            local head = type(data) == "string" and data:sub(1, 4) or ""
            return #head == 4 and (head == "\0\1\0\0" or head == "true" or head == "OTTO")
        end
        -- downloads one TTF into the workspace once (cached), returns its asset id
        local function fetchFont(fileName)
            local path = FONT_DIR .. "/" .. fileName
            local data = isfile(path) and readfile(path) or nil
            if not validTtf(data) then
                local url = FONT_BASE .. fileName
                local okGet, body = pcall(function()
                    return game:HttpGet(url)
                end)
                if not okGet then
                    local req = (request or http_request or (syn and syn.request) or (http and http.request))
                    local res = req and req({Url = url, Method = "GET"})
                    body = res and res.Body
                end
                assert(validTtf(body), "font download failed: " .. fileName)
                writefile(path, body)
            end
            return getAsset(path)
        end
        local regularAsset = fetchFont(FONT_FILES.Regular)
        local okMedium, mediumAsset = pcall(fetchFont, FONT_FILES.Medium)
        if not okMedium then
            mediumAsset = regularAsset -- no Medium file: fall back to Regular for the heavier weights
        end
        local jsonPath = FONT_DIR .. "/NullSans.json"
        local faces = {}
        for _, face in ipairs({{"Regular", 400, regularAsset}, {"Medium", 500, mediumAsset},
            {"SemiBold", 600, mediumAsset}, {"Bold", 700, mediumAsset}}) do
            faces[#faces + 1] = {name = face[1], weight = face[2], style = "normal", assetId = face[3]}
        end
        writefile(jsonPath, HttpService:JSONEncode({name = "NullSans", faces = faces}))
        return getAsset(jsonPath)
    end)
    if ok and family then
        return family
    end
    return nil
end

local customFamily = loadCustomFont()
local FONT, FONT_MEDIUM
if customFamily then
    local okFont = pcall(function()
        FONT = Font.new(customFamily)
        FONT_MEDIUM = Font.new(customFamily, Enum.FontWeight.Medium)
    end)
    if not okFont then
        FONT, FONT_MEDIUM = nil, nil
    end
end
FONT = FONT or Font.new(FONT_PATH)
FONT_MEDIUM = FONT_MEDIUM or Font.new(FONT_PATH, Enum.FontWeight.Medium)
local CUSTOM_FONT_OK = customFamily ~= nil and FONT ~= nil
-- NullSans has no accents (Spanish / Vietnamese), so those languages switch to BuilderSans
local FONT_FALLBACK = Font.new(FONT_PATH)
local FONT_FALLBACK_MEDIUM = Font.new(FONT_PATH, Enum.FontWeight.Medium)

-- ============================================================
--  Language / translation core
-- ============================================================
--[[I18N-BEGIN]]
local LANGS = {
    {code = "id", flag = "id"},
    {code = "en", flag = "en"},
    {code = "es", flag = "es"},
    {code = "vi", flag = "vi"},
}

-- language names, written in every UI language: LANG_NAMES[ui language][language]
local LANG_NAMES = {
    id = {id = "Indonesia", en = "Inggris", es = "Spanyol", vi = "Vietnam"},
    en = {id = "Indonesian", en = "English", es = "Spanish", vi = "Vietnamese"},
    es = {id = "Indonesio", en = "Inglés", es = "Español", vi = "Vietnamita"},
    vi = {id = "Tiếng Indonesia", en = "Tiếng Anh", es = "Tiếng Tây Ban Nha", vi = "Tiếng Việt"},
}

local I18N = {
    Lang = "en",
    Auto = true,        -- translate unknown text online (Google) and cache it
    Index = {},         -- normalized text -> {id=, en=, es=, vi=}
    Cache = {},         -- Cache[lang][source text] = translation (online results, saved to disk)
    Pending = {},
    Failed = {},
    Queue = {},
    Workers = 0,
    SaveQueued = false,
    NoHttp = false,
}

local LANG_FILE = FONT_DIR .. "/language.txt"
local CACHE_FILE = FONT_DIR .. "/translations.json"

local function validLang(code)
    for _, lang in ipairs(LANGS) do
        if lang.code == code then
            return true
        end
    end
    return false
end

local function normKey(text)
    return (text:lower():gsub("^%s+", ""):gsub("%s+$", ""))
end

local function ensureFolder()
    pcall(function()
        if makefolder and isfolder and not isfolder(FONT_DIR) then
            makefolder(FONT_DIR)
        end
    end)
end

-- entries: { ["source text"] = {id = "...", en = "...", es = "...", vi = "..."} }
local function addEntries(entries)
    for source, entry in pairs(entries) do
        if type(source) == "string" and type(entry) == "table" then
            I18N.Index[normKey(source)] = entry
            for _, lang in ipairs(LANGS) do
                local variant = entry[lang.code]
                if type(variant) == "string" then
                    local key = normKey(variant)
                    I18N.Index[key] = I18N.Index[key] or entry
                end
            end
        end
    end
end

do
    local list = {
        {"About", "Tentang", "Acerca de", "Giới thiệu"},
        {"Can you join?", "Mau gabung?", "¿Quieres unirte?", "Bạn có muốn tham gia không?"},
        {"By Coops, Website: https://coop-website.wasmer.app", "Oleh Coops, Website: https://coop-website.wasmer.app",
            "Por Coops, sitio web: https://coop-website.wasmer.app", "Bởi Coops, Website: https://coop-website.wasmer.app"},
        {"Copy Website Link", "Salin Link Website", "Copiar enlace del sitio web", "Sao chép liên kết website"},
        {"Copy", "Salin", "Copiar", "Sao chép"},
        {"Copied!", "Tersalin!", "¡Copiado!", "Đã sao chép!"},
        {"Website link has been copied!", "Link website sudah disalin!", "¡El enlace del sitio web se ha copiado!", "Đã sao chép liên kết website!"},
        {"Failed", "Gagal", "Falló", "Thất bại"},
        {"Your executor doesn't support setclipboard", "Executor lu nggak support setclipboard",
            "Tu executor no es compatible con setclipboard", "Executor của bạn không hỗ trợ setclipboard"},
        {"Notify by Null", "Notifikasi dari Null", "Notificación de Null", "Thông báo từ Null"},
        {"NullUI Created by Coops Team", "NullUI dibuat oleh Tim Coops", "NullUI creado por el equipo de Coops", "NullUI được tạo bởi nhóm Coops"},
        {"Run", "Jalankan", "Ejecutar", "Chạy"},
        {"None", "Tidak ada", "Ninguno", "Không có"},
        {"Search...", "Cari...", "Buscar...", "Tìm kiếm..."},
        {"Type here...", "Ketik di sini...", "Escribe aquí...", "Nhập tại đây..."},
        {"Select...", "Pilih...", "Seleccionar...", "Chọn..."},
        {"Main", "Utama", "Principal", "Chính"},
        {"Home", "Beranda", "Inicio", "Trang chủ"},
        {"Settings", "Pengaturan", "Ajustes", "Cài đặt"},
        {"Language", "Bahasa", "Idioma", "Ngôn ngữ"},
        {"Close", "Tutup", "Cerrar", "Đóng"},
        {"Minimize", "Perkecil", "Minimizar", "Thu nhỏ"},
        {"Open", "Buka", "Abrir", "Mở"},
        {"Enabled", "Aktif", "Activado", "Đã bật"},
        {"Disabled", "Nonaktif", "Desactivado", "Đã tắt"},
        {"Enable", "Aktifkan", "Activar", "Bật"},
        {"Disable", "Nonaktifkan", "Desactivar", "Tắt"},
        {"On", "Nyala", "Activado", "Bật"},
        {"Off", "Mati", "Desactivado", "Tắt"},
        {"Speed", "Kecepatan", "Velocidad", "Tốc độ"},
        {"Walk Speed", "Kecepatan Jalan", "Velocidad al caminar", "Tốc độ đi bộ"},
        {"Jump", "Lompat", "Saltar", "Nhảy"},
        {"Jump Power", "Kekuatan Lompat", "Fuerza de salto", "Sức nhảy"},
        {"Fly", "Terbang", "Volar", "Bay"},
        {"Player", "Pemain", "Jugador", "Người chơi"},
        {"Players", "Pemain", "Jugadores", "Người chơi"},
        {"Visuals", "Visual", "Visuales", "Hình ảnh"},
        {"Combat", "Pertarungan", "Combate", "Chiến đấu"},
        {"Teleport", "Teleportasi", "Teletransporte", "Dịch chuyển"},
        {"Misc", "Lainnya", "Varios", "Khác"},
        {"Credits", "Kredit", "Créditos", "Ghi công"},
        {"Theme", "Tema", "Tema", "Giao diện"},
        {"Color", "Warna", "Color", "Màu sắc"},
        {"Volume", "Volume", "Volumen", "Âm lượng"},
        {"Loop", "Ulangi", "Repetir", "Lặp lại"},
        {"Play", "Putar", "Reproducir", "Phát"},
        {"Pause", "Jeda", "Pausa", "Tạm dừng"},
        {"Playing", "Memutar", "Reproduciendo", "Đang phát"},
        {"Ended", "Selesai", "Finalizado", "Đã kết thúc"},
        {"Loaded", "Termuat", "Cargado", "Đã tải"},
        {"Loading...", "Memuat...", "Cargando...", "Đang tải..."},
        {"Downloading video...", "Mengunduh video...", "Descargando video...", "Đang tải video..."},
        {"Resolving YouTube...", "Memproses YouTube...", "Resolviendo YouTube...", "Đang xử lý YouTube..."},
        {"Error", "Error", "Error", "Lỗi"},
        {"Success", "Berhasil", "Éxito", "Thành công"},
        {"Warning", "Peringatan", "Advertencia", "Cảnh báo"},
        {"Info", "Info", "Información", "Thông tin"},
        {"Notification", "Notifikasi", "Notificación", "Thông báo"},
        {"Save", "Simpan", "Guardar", "Lưu"},
        {"Reset", "Atur ulang", "Restablecer", "Đặt lại"},
        {"Apply", "Terapkan", "Aplicar", "Áp dụng"},
        {"Cancel", "Batal", "Cancelar", "Hủy"},
        {"Yes", "Ya", "Sí", "Có"},
        {"No", "Tidak", "No", "Không"},
        {"Keybind", "Tombol pintas", "Atajo de teclado", "Phím tắt"},
        {"Toggle", "Sakelar", "Interruptor", "Công tắc"},
        {"Button", "Tombol", "Botón", "Nút"},
        {"Slider", "Penggeser", "Control deslizante", "Thanh trượt"},
        {"Dropdown", "Dropdown", "Menú desplegable", "Danh sách thả xuống"},
        {"Input", "Input", "Entrada", "Ô nhập"},
        {"Label", "Label", "Etiqueta", "Nhãn"},
        {"Section", "Bagian", "Sección", "Phần"},
        {"Element", "Elemen", "Elemento", "Phần tử"},
    }
    local entries = {}
    for _, row in ipairs(list) do
        entries[row[1]] = {en = row[1], id = row[2], es = row[3], vi = row[4]}
    end
    addEntries(entries)
end

-- saved language > Roblox language of the player > English
local function detectLanguage()
    local saved
    pcall(function()
        if isfile and isfile(LANG_FILE) then
            saved = readfile(LANG_FILE):gsub("%s+", "")
        end
    end)
    if saved and validLang(saved) then
        return saved
    end
    for _, property in ipairs({"RobloxLocaleId", "SystemLocaleId"}) do
        local ok, locale = pcall(function()
            return game:GetService("LocalizationService")[property]
        end)
        local code = ok and type(locale) == "string" and locale:lower():match("^(%a+)") or nil
        if code and validLang(code) then
            return code
        end
    end
    return "en"
end

local function loadCache()
    pcall(function()
        if isfile and isfile(CACHE_FILE) then
            local data = HttpService:JSONDecode(readfile(CACHE_FILE))
            if type(data) == "table" then
                for lang, map in pairs(data) do
                    if validLang(lang) and type(map) == "table" then
                        I18N.Cache[lang] = map
                    end
                end
            end
        end
    end)
end

local function queueSave()
    if I18N.SaveQueued or not writefile then
        return
    end
    I18N.SaveQueued = true
    task.delay(2, function()
        I18N.SaveQueued = false
        pcall(function()
            ensureFolder()
            writefile(CACHE_FILE, HttpService:JSONEncode(I18N.Cache))
        end)
    end)
end

local function googleTranslate(text, lang)
    local url = "https://translate.googleapis.com/translate_a/single?client=gtx&sl=auto&tl=" .. lang
        .. "&dt=t&q=" .. HttpService:UrlEncode(text)
    local ok, body = pcall(function()
        return game:HttpGet(url)
    end)
    if not ok then
        local req = request or http_request or (syn and syn.request) or (http and http.request)
        if not req then
            I18N.NoHttp = true
            error("no http function")
        end
        local res = req({Url = url, Method = "GET"})
        body = res and res.Body
    end
    local data = HttpService:JSONDecode(body)
    local out = {}
    for _, segment in ipairs(data[1] or {}) do
        if type(segment[1]) == "string" then
            out[#out + 1] = segment[1]
        end
    end
    return table.concat(out)
end

local function worker()
    while #I18N.Queue > 0 and not I18N.NoHttp do
        local job = table.remove(I18N.Queue, 1)
        local ok, result = pcall(googleTranslate, job.text, job.lang)
        I18N.Pending[job.key] = nil
        if ok and type(result) == "string" and result ~= "" then
            I18N.Cache[job.lang] = I18N.Cache[job.lang] or {}
            I18N.Cache[job.lang][job.text] = result
            queueSave()
            if job.lang == I18N.Lang and I18N.onTranslated then
                I18N.onTranslated()
            end
        else
            I18N.Failed[job.key] = true
        end
    end
    I18N.Workers -= 1
end

local function enqueue(text, lang)
    local key = lang .. "\0" .. text
    if I18N.Pending[key] or I18N.Failed[key] or #text > 400 or I18N.NoHttp then
        return
    end
    I18N.Pending[key] = true
    table.insert(I18N.Queue, {text = text, lang = lang, key = key})
    if I18N.Workers < 3 then
        I18N.Workers += 1
        task.spawn(worker)
    end
end

local function lookup(text, lang)
    local entry = I18N.Index[normKey(text)]
    if entry and type(entry[lang]) == "string" then
        return entry[lang]
    end
    local cache = I18N.Cache[lang]
    return cache and cache[text] or nil
end

-- returns the text in `lang` (default: current language). Unknown text is translated online in the
-- background (if enabled); until the result arrives the original text is returned.
function I18N.translate(text, lang)
    lang = lang or I18N.Lang
    if type(text) ~= "string" or not text:find("%a%a") then
        return text
    end
    local hit = lookup(text, lang)
    if hit then
        return hit
    end
    -- "50 studs" -> keep the number, translate the rest
    local prefix, rest = text:match("^([%d%s%.,%%%-%+:/]+)(.*)$")
    if prefix and rest ~= "" and rest:find("%a") then
        return prefix .. I18N.translate(rest, lang)
    end
    -- "Option A, Option B" (multi select summary) -> translate every item on its own
    if text:find(", ", 1, true) and not text:find("[%.!%?]") then
        local parts = string.split(text, ", ")
        local short = #parts > 1
        for _, part in ipairs(parts) do
            local words = 0
            for _ in part:gmatch("%S+") do
                words += 1
            end
            if words > 4 then
                short = false
            end
        end
        if short then
            for index, part in ipairs(parts) do
                parts[index] = I18N.translate(part, lang)
            end
            return table.concat(parts, ", ")
        end
    end
    if I18N.Auto then
        enqueue(text, lang)
    end
    return text
end

I18N.Lang = detectLanguage()
loadCache()
--[[I18N-END]]


local Library = {
    Version = "1.3.0",
    Flags = {},
    Transparency = 0,
    FontLoaded = false,
    DiacriticFallback = true, -- es / vi use BuilderSans (accents); set false to keep NullSans everywhere
    Windows = {},
    Icons = Icons,
}

Library.Themes = {
    Default = {
        Panel = rgb(24, 24, 24), Field = rgb(17, 17, 17), Border = rgb(44, 44, 44),
        Text = rgb(242, 242, 242), Muted = rgb(174, 174, 174),
        Accent = rgb(230, 230, 230), AccentHover = rgb(250, 250, 250), AccentText = rgb(24, 24, 24),
        Hover = rgb(36, 36, 36),
    },
    Amethyst = {
        Panel = rgb(28, 20, 38), Field = rgb(20, 14, 28), Border = rgb(58, 42, 78),
        Text = rgb(244, 238, 252), Muted = rgb(178, 162, 200),
        Accent = rgb(170, 110, 235), AccentHover = rgb(190, 140, 248), AccentText = rgb(15, 8, 22),
        Hover = rgb(42, 30, 58),
    },
    Galaxy = {
        Panel = rgb(18, 16, 34), Field = rgb(12, 10, 24), Border = rgb(44, 40, 82),
        Text = rgb(238, 238, 255), Muted = rgb(160, 160, 200),
        Accent = rgb(120, 100, 255), AccentHover = rgb(150, 130, 255), AccentText = rgb(10, 8, 24),
        Hover = rgb(30, 28, 58),
    },
    Midnight = {
        Panel = rgb(14, 18, 30), Field = rgb(9, 12, 22), Border = rgb(32, 40, 64),
        Text = rgb(232, 238, 250), Muted = rgb(150, 162, 188),
        Accent = rgb(88, 130, 230), AccentHover = rgb(118, 155, 245), AccentText = rgb(8, 12, 24),
        Hover = rgb(24, 32, 52),
    },
    Violet = {
        Panel = rgb(26, 18, 40), Field = rgb(18, 12, 30), Border = rgb(62, 44, 92),
        Text = rgb(246, 240, 255), Muted = rgb(184, 168, 210),
        Accent = rgb(138, 92, 246), AccentHover = rgb(160, 120, 255), AccentText = rgb(255, 255, 255),
        Hover = rgb(40, 28, 62),
    },
    Blue = {
        Panel = rgb(16, 22, 36), Field = rgb(11, 16, 28), Border = rgb(36, 52, 84),
        Text = rgb(240, 245, 255), Muted = rgb(160, 175, 205),
        Accent = rgb(59, 130, 246), AccentHover = rgb(96, 155, 255), AccentText = rgb(255, 255, 255),
        Hover = rgb(28, 40, 66),
    },
    Ocean = {
        Panel = rgb(12, 28, 34), Field = rgb(8, 20, 26), Border = rgb(28, 64, 76),
        Text = rgb(234, 248, 250), Muted = rgb(150, 184, 192),
        Accent = rgb(34, 190, 200), AccentHover = rgb(70, 214, 224), AccentText = rgb(6, 22, 26),
        Hover = rgb(22, 48, 58),
    },
    Black = {
        Panel = rgb(10, 10, 10), Field = rgb(4, 4, 4), Border = rgb(30, 30, 30),
        Text = rgb(255, 255, 255), Muted = rgb(150, 150, 150),
        Accent = rgb(255, 255, 255), AccentHover = rgb(225, 225, 225), AccentText = rgb(0, 0, 0),
        Hover = rgb(24, 24, 24),
    },
}

local function resolveTheme(theme)
    local base = Library.Themes.Default
    local source = base
    if type(theme) == "table" then
        source = theme
    elseif type(theme) == "string" and Library.Themes[theme] then
        source = Library.Themes[theme]
    end
    local out = {}
    for key, value in pairs(base) do
        out[key] = source[key] or value
    end
    return out
end

-- Ikon gti dipakai duluan; nama yang tidak ada padanannya tetap pakai Lucide
local gtiIcon = (function()
    local ok, gti = pcall(function()
        return loadstring(game:HttpGet("https://raw.githubusercontent.com/NullPlayers/Null-Project/refs/heads/main/gti.lua"))()
    end)
    if not ok then warn("NullUI: gti gagal dimuat: " .. tostring(gti)) end

    local NAMES = {}
    for name in ("addfile arrow autoexecnotify battery bolt clear clipboard clock close cloud console controller delete discord dropdown eraser error errornotify execute exit file filedownload filenclipboard filter home info infonotify key localfile logo open options play save search settings sheildnotify star successnotify sunlarge sunsmall tallarrow telegram textwindow tick timer unverified verified views warning warningred website wifi"):gmatch("%S+") do NAMES[name] = name end
    NAMES.shieldnotify = "sheildnotify"

    local ALIAS = {
        ["alert-circle"] = "warning",
        ["alert-triangle"] = "warning",
        ["alert-octagon"] = "error",
        ["arrow-right"] = "arrow",
        ["battery-full"] = "battery",
        ["battery-medium"] = "battery",
        ["battery-low"] = "battery",
        ["charge"] = "bolt",
        ["electricity"] = "bolt",
        ["check"] = "tick",
        ["check-circle"] = "successnotify",
        ["x"] = "close",
        ["x-circle"] = "delete",
        ["x-octagon"] = "error",
        ["chevron-down"] = "dropdown",
        ["chevron-right"] = "tallarrow",
        ["terminal"] = "console",
        ["terminal-square"] = "console",
        ["gamepad"] = "controller",
        ["gamepad-2"] = "controller",
        ["trash"] = "clear",
        ["trash-2"] = "clear",
        ["eye"] = "views",
        ["log-out"] = "exit",
        ["file-plus"] = "addfile",
        ["download"] = "filedownload",
        ["copy"] = "filenclipboard",
        ["hard-drive"] = "localfile",
        ["link"] = "open",
        ["external-link"] = "open",
        ["menu"] = "options",
        ["more-horizontal"] = "options",
        ["globe"] = "website",
        ["info"] = "infonotify",
        ["shield"] = "sheildnotify",
        ["shield-alert"] = "sheildnotify",
        ["refresh-cw"] = "autoexecnotify",
        ["send"] = "execute",
        ["sun"] = "sunlarge",
        ["play-circle"] = "play",
    }

    return function(icon)
        if not ok then return nil end
        local key = icon:lower()
        key = ALIAS[key] or NAMES[key]
        if not key then return nil end
        local success, id = pcall(function() return gti.icons[key] end)
        if success and id ~= "" then return id end
        return nil
    end
end)()

local function resolveIcon(icon)
    if icon == nil or icon == false or icon == "" then
        return nil
    end
    if type(icon) == "number" then
        return "rbxassetid://" .. icon
    end
    if type(icon) == "string" then
        local found = gtiIcon(icon) or Icons[icon] or Icons[icon:lower()]
        if found then
            return found
        end
        if icon:match("^%d+$") then
            return "rbxassetid://" .. icon
        end
        return icon
    end
    return nil
end

local function create(className, props, children)
    local instance = Instance.new(className)
    local parent = props.Parent
    props.Parent = nil
    for key, value in pairs(props) do
        if key == "NoTr" then
            -- NoTr = true: the language system leaves this text alone (key names, hex codes, ...)
            if value then
                instance:SetAttribute("NoTr", true)
            end
        else
            instance[key] = value
        end
    end
    for _, child in ipairs(children or {}) do
        child.Parent = instance
    end
    instance.Parent = parent
    return instance
end

local function corner(radius)
    return create("UICorner", {CornerRadius = type(radius) == "number" and UDim.new(0, radius) or radius})
end

local FULL = UDim.new(1, 0)

local function pad(left, right, top, bottom)
    return create("UIPadding", {
        PaddingLeft = UDim.new(0, left),
        PaddingRight = UDim.new(0, right or left),
        PaddingTop = UDim.new(0, top or left),
        PaddingBottom = UDim.new(0, bottom or top or left),
    })
end

local function listLayout(padding)
    return create("UIListLayout", {Padding = UDim.new(0, padding or 8), SortOrder = Enum.SortOrder.LayoutOrder})
end

local function fire(callback, ...)
    if type(callback) ~= "function" then
        return
    end
    local ok, err = pcall(callback, ...)
    if not ok then
        warn("[NullUI] Callback error: " .. tostring(err))
    end
end

local function getCallback(opts)
    return opts.Callback or opts.Function or opts.Func or function() end
end

local function norm(opts, key)
    if type(opts) == "string" then
        return {[key or "Name"] = opts}
    end
    return opts or {}
end

local function toHex(color)
    return string.format("#%02X%02X%02X",
        math.floor(color.R * 255 + 0.5),
        math.floor(color.G * 255 + 0.5),
        math.floor(color.B * 255 + 0.5))
end

local activeTweens = setmetatable({}, {__mode = "k"})

-- style / direction are optional (default: Quart Out). Closing animations use an "In" curve
-- so the motion is actually visible instead of finishing in the first few frames.
local function tween(instance, props, duration, channel, style, direction)
    channel = channel or "main"
    local bag = activeTweens[instance]
    if not bag then
        bag = {}
        activeTweens[instance] = bag
    end
    if bag[channel] then
        bag[channel]:Cancel()
    end
    local t = TweenService:Create(instance,
        TweenInfo.new(duration or 0.18, style or Enum.EasingStyle.Quart, direction or Enum.EasingDirection.Out), props)
    bag[channel] = t
    t:Play()
    return t
end

local function apply(instance, props, animated, duration, channel, style, direction)
    if animated then
        return tween(instance, props, duration, channel, style, direction)
    end
    local bag = activeTweens[instance]
    local running = bag and bag[channel or "main"]
    if running then
        running:Cancel()
    end
    for key, value in pairs(props) do
        instance[key] = value
    end
end

local function getGuiParent()
    local ok, result = pcall(function()
        return gethui and gethui()
    end)
    if ok and typeof(result) == "Instance" then
        return result
    end
    return player:WaitForChild("PlayerGui")
end

local function isPress(input)
    return input.UserInputType == Enum.UserInputType.MouseButton1
        or input.UserInputType == Enum.UserInputType.Touch
end

local function isMove(input)
    return input.UserInputType == Enum.UserInputType.MouseMovement
        or input.UserInputType == Enum.UserInputType.Touch
end

local TREE_FADE_PROPS = {
    {"GuiObject", "BackgroundTransparency"},
    {"TextLabel", "TextTransparency"}, {"TextButton", "TextTransparency"}, {"TextBox", "TextTransparency"},
    {"ImageLabel", "ImageTransparency"}, {"ImageButton", "ImageTransparency"},
    {"ScrollingFrame", "ScrollBarImageTransparency"},
    {"UIStroke", "Transparency"},
}

-- returns {Property = currentValue} for every fadeable property of one instance (or nil)
local function readFade(instance)
    local values
    for _, entry in ipairs(TREE_FADE_PROPS) do
        if instance:IsA(entry[1]) then
            values = values or {}
            values[entry[2]] = instance[entry[2]]
        end
    end
    return values
end

local function collectFade(rootInstance)
    local out = {}
    local rootValues = readFade(rootInstance)
    if rootValues then
        out[rootInstance] = rootValues
    end
    for _, descendant in ipairs(rootInstance:GetDescendants()) do
        local values = readFade(descendant)
        if values then
            out[descendant] = values
        end
    end
    return out
end

-- every fadeable property of the cached instances -> fully transparent
local function setHiddenNow(cache)
    for instance, values in pairs(cache) do
        for property in pairs(values) do
            instance[property] = 1
        end
    end
end

local function tweenHidden(cache, duration, style, direction)
    for instance, values in pairs(cache) do
        local hidden = {}
        for property in pairs(values) do
            hidden[property] = 1
        end
        tween(instance, hidden, duration, "fade", style, direction)
    end
end

local function tweenShown(cache, duration, style, direction)
    for instance, values in pairs(cache) do
        tween(instance, values, duration, "fade", style, direction)
    end
end

-- waits (max ~0.5s) until an automatically sized instance has a real height
local function measureHeight(instance)
    local deadline = os.clock() + 0.5
    while instance.AbsoluteSize.Y <= 0 and os.clock() < deadline do
        RunService.Heartbeat:Wait()
    end
    return instance.AbsoluteSize.Y
end

-- ============================================================
--  Classes
-- ============================================================
local WindowClass = {}
WindowClass.__index = WindowClass

local TabClass = {}
TabClass.__index = TabClass

function WindowClass:_connect(signal, callback)
    local connection = signal:Connect(callback)
    table.insert(self.Connections, connection)
    return connection
end

function WindowClass:_bind(instance, property, token)
    instance[property] = self.Theme[token]
    table.insert(self._binds, {instance, property, token})
end

function WindowClass:_refresher(callback)
    table.insert(self._refreshers, callback)
end

local function addStroke(win, parent, token)
    local stroke = create("UIStroke", {
        Thickness = 1,
        LineJoinMode = Enum.LineJoinMode.Round,
        ApplyStrokeMode = Enum.ApplyStrokeMode.Border,
        Parent = parent,
    })
    win:_bind(stroke, "Color", token or "Border")
    return stroke
end

local function bindDrag(win, handle, callbacks)
    local active = false
    win:_connect(handle.InputBegan, function(input)
        if isPress(input) then
            active = true
            callbacks.Start(input.Position)
        end
    end)
    win:_connect(UserInputService.InputChanged, function(input)
        if active and isMove(input) then
            callbacks.Move(input.Position)
        end
    end)
    win:_connect(UserInputService.InputEnded, function(input)
        if active and isPress(input) then
            active = false
            if callbacks.Finish then
                callbacks.Finish()
            end
        end
    end)
end

-- keeps a UDim2 position on screen: at least keepX px stay visible horizontally, the top edge
-- stays inside the screen and at least keepY px stay visible vertically
local function clampPosition(screen, size, anchor, position, keepX, keepY)
    if screen.X <= 0 or screen.Y <= 0 then
        return position
    end
    local px = position.X.Scale * screen.X + position.X.Offset
    local py = position.Y.Scale * screen.Y + position.Y.Offset
    local left = px - anchor.X * size.X
    local top = py - anchor.Y * size.Y
    local minLeft = keepX - size.X
    local maxLeft = math.max(screen.X - keepX, minLeft)
    local maxTop = math.max(screen.Y - keepY, 0)
    left = math.clamp(left, minLeft, maxLeft)
    top = math.clamp(top, 0, maxTop)
    px = left + anchor.X * size.X
    py = top + anchor.Y * size.Y
    return UDim2.new(position.X.Scale, px - position.X.Scale * screen.X,
        position.Y.Scale, py - position.Y.Scale * screen.Y)
end

-- ============================================================
--  Library API
-- ============================================================
-- ============================================================
--  Language UI: flags, text observer, selector
-- ============================================================
local FLAG_W, FLAG_H = 22, 15

-- flags are drawn with frames (emoji flags don't render in Roblox)
local function makeFlag(win, code, parent, position)
    local backgrounds = {
        id = Color3.fromRGB(206, 17, 38),
        en = Color3.fromRGB(1, 33, 105),
        es = Color3.fromRGB(170, 21, 27),
        vi = Color3.fromRGB(218, 37, 29),
    }
    local flag = create("Frame", {
        Name = "Flag_" .. code, BorderSizePixel = 0, ClipsDescendants = true,
        BackgroundColor3 = backgrounds[code] or Color3.new(1, 1, 1),
        Position = position, Size = UDim2.fromOffset(FLAG_W, FLAG_H), Parent = parent,
    })
    local function bar(color, x, y, w, h)
        create("Frame", {
            BorderSizePixel = 0, BackgroundColor3 = color,
            Position = UDim2.fromOffset(x, y), Size = UDim2.fromOffset(w, h), Parent = flag,
        })
    end
    local function diagonal(color, thickness, rotation)
        create("Frame", {
            BorderSizePixel = 0, BackgroundColor3 = color, AnchorPoint = Vector2.new(0.5, 0.5),
            Position = UDim2.fromOffset(FLAG_W / 2, FLAG_H / 2),
            Size = UDim2.fromOffset(FLAG_W + FLAG_H, thickness), Rotation = rotation, Parent = flag,
        })
    end
    local white = Color3.new(1, 1, 1)
    if code == "id" then
        bar(white, 0, FLAG_H / 2, FLAG_W, FLAG_H / 2)
    elseif code == "es" then
        bar(Color3.fromRGB(241, 191, 0), 0, FLAG_H * 0.25, FLAG_W, FLAG_H * 0.5)
    elseif code == "vi" then
        local star = resolveIcon("star")
        create("ImageLabel", {
            BackgroundTransparency = 1, Image = star or "", ImageColor3 = Color3.fromRGB(255, 255, 0),
            AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromScale(0.5, 0.5),
            Size = UDim2.fromOffset(11, 11), Parent = flag,
        })
    elseif code == "en" then
        local angle = math.deg(math.atan2(FLAG_H, FLAG_W))
        local red = Color3.fromRGB(200, 16, 46)
        diagonal(white, 3.2, angle)
        diagonal(white, 3.2, -angle)
        diagonal(red, 1.2, angle)
        diagonal(red, 1.2, -angle)
        bar(white, 0, (FLAG_H - 4.6) / 2, FLAG_W, 4.6)
        bar(white, (FLAG_W - 4.6) / 2, 0, 4.6, FLAG_H)
        bar(red, 0, (FLAG_H - 2.6) / 2, FLAG_W, 2.6)
        bar(red, (FLAG_W - 2.6) / 2, 0, 2.6, FLAG_H)
    end
    addStroke(win, flag, "Border")
    return flag
end

-- uses the fallback font (BuilderSans) for languages whose accents NullSans doesn't have
local function wantFallbackFont()
    return CUSTOM_FONT_OK and Library.DiacriticFallback ~= false and (I18N.Lang == "es" or I18N.Lang == "vi")
end

local function fixFont(instance)
    if not CUSTOM_FONT_OK then
        return
    end
    local ok, face = pcall(function()
        return instance.FontFace
    end)
    if not ok then
        return
    end
    local heavy = face.Weight.Value >= 500
    if wantFallbackFont() then
        if face.Family == FONT.Family then
            instance.FontFace = heavy and FONT_FALLBACK_MEDIUM or FONT_FALLBACK
        end
    elseif face.Family == FONT_FALLBACK.Family then
        instance.FontFace = heavy and FONT_MEDIUM or FONT
    end
end

-- watches every TextLabel / TextButton text and every TextBox placeholder of the window:
-- whatever the library (or your script) writes there is shown in the current language.
-- Instances with the attribute NoTr are skipped.
local function attachI18N(win, gui)
    local registry = setmetatable({}, {__mode = "k"})
    win._i18nRegistry = registry

    local function show(instance, property, entry)
        local shown = I18N.translate(entry.source)
        entry.shown = shown
        if instance[property] ~= shown then
            instance[property] = shown
        end
        fixFont(instance)
    end

    local function track(instance, property)
        local slots = registry[instance]
        if not slots then
            slots = {}
            registry[instance] = slots
        end
        if slots[property] then
            return
        end
        local entry = {source = instance[property]}
        slots[property] = entry
        show(instance, property, entry)
        instance:GetPropertyChangedSignal(property):Connect(function()
            local current = instance[property]
            if current == entry.shown then
                return -- our own change
            end
            entry.source = current
            show(instance, property, entry)
        end)
    end

    local function consider(instance)
        if win.Destroyed or instance:GetAttribute("NoTr") then
            return
        end
        if instance:IsA("TextLabel") or instance:IsA("TextButton") then
            track(instance, "Text")
        elseif instance:IsA("TextBox") then
            track(instance, "PlaceholderText")
        end
    end

    for _, descendant in ipairs(gui:GetDescendants()) do
        consider(descendant)
    end
    gui.DescendantAdded:Connect(function(descendant)
        task.defer(consider, descendant)
    end)

    function win._i18nRefresh()
        for instance, slots in pairs(registry) do
            if instance.Parent then
                for property, entry in pairs(slots) do
                    show(instance, property, entry)
                end
            end
        end
    end
end

local function buildLanguageSelector(win, topbar, body)
    local buttonWidth = 56
    local langButton = create("TextButton", {
        Name = "Language", Text = "", AutoButtonColor = false, BorderSizePixel = 0,
        Position = UDim2.new(1, -(80 + buttonWidth), 0, 20), Size = UDim2.fromOffset(buttonWidth, 24), Parent = topbar,
    }, {corner(6)})
    win:_bind(langButton, "BackgroundColor3", "Panel")

    local buttonFlags = {}
    for _, lang in ipairs(LANGS) do
        local flag = makeFlag(win, lang.flag, langButton, UDim2.fromOffset(7, 4.5))
        flag.Visible = false
        buttonFlags[lang.code] = flag
    end
    local chevron = create("ImageLabel", {
        BackgroundTransparency = 1, Image = resolveIcon("chevron-down") or "",
        Position = UDim2.fromOffset(34, 5), Size = UDim2.fromOffset(14, 14), Parent = langButton,
    })
    win:_bind(chevron, "ImageColor3", "Muted")

    -- popup (child of the body, above everything) + a click catcher behind it ------------
    local popupHeight = #LANGS * 32 + (#LANGS - 1) * 2 + 12
    local catcher = create("TextButton", {
        Name = "LanguageCatcher", Text = "", AutoButtonColor = false, BackgroundTransparency = 1,
        Visible = false, Size = UDim2.fromScale(1, 1), ZIndex = 30, Parent = body,
    })
    local popup = create("Frame", {
        Name = "LanguagePopup", Visible = false, BorderSizePixel = 0,
        AnchorPoint = Vector2.new(1, 0), Position = UDim2.new(1, -18, 0, 52),
        Size = UDim2.fromOffset(210, popupHeight), ZIndex = 31, Parent = body,
    }, {corner(8)})
    win:_bind(popup, "BackgroundColor3", "Field")
    addStroke(win, popup)
    local popupScale = create("UIScale", {Scale = 1, Parent = popup})

    local rows = {}
    for index, lang in ipairs(LANGS) do
        local row = create("TextButton", {
            Name = lang.code, Text = "", AutoButtonColor = false, BorderSizePixel = 0,
            Position = UDim2.fromOffset(6, 6 + (index - 1) * 34), Size = UDim2.new(1, -12, 0, 32), Parent = popup,
        }, {corner(6)})
        makeFlag(win, lang.flag, row, UDim2.fromOffset(10, 8.5))
        local label = create("TextLabel", {
            NoTr = true, BackgroundTransparency = 1, Text = "", FontFace = FONT_MEDIUM, TextSize = 14,
            TextXAlignment = Enum.TextXAlignment.Left, TextTruncate = Enum.TextTruncate.AtEnd,
            Position = UDim2.fromOffset(44, 0), Size = UDim2.new(1, -74, 1, 0), Parent = row,
        })
        win:_bind(label, "TextColor3", "Text")
        local check = create("ImageLabel", {
            BackgroundTransparency = 1, Image = resolveIcon("check") or "", Visible = false,
            AnchorPoint = Vector2.new(1, 0.5), Position = UDim2.new(1, -8, 0.5, 0), Size = UDim2.fromOffset(16, 16), Parent = row,
        })
        win:_bind(check, "ImageColor3", "Text")
        rows[index] = {code = lang.code, row = row, label = label, check = check}
    end

    local open = false
    local function setOpen(state)
        if state == open then
            return
        end
        open = state
        if state then
            popup.Visible = true
            catcher.Visible = true
            popupScale.Scale = 0.94
            tween(popupScale, {Scale = 1}, 0.14, "motion", Enum.EasingStyle.Quart, Enum.EasingDirection.Out)
        else
            catcher.Visible = false
            tween(popupScale, {Scale = 0.94}, 0.1, "motion", Enum.EasingStyle.Quart, Enum.EasingDirection.In)
            task.delay(0.1, function()
                if not open and popup.Parent then
                    popup.Visible = false
                end
            end)
        end
    end
    win._closeLanguage = function()
        setOpen(false)
    end

    local function paintRows()
        local theme = win.Theme
        for _, item in ipairs(rows) do
            local selected = item.code == I18N.Lang
            item.row.BackgroundColor3 = selected and theme.Hover or theme.Field
            item.check.Visible = selected
        end
    end

    -- called on language change and on theme change (win:_refresher)
    local function refresh()
        for code, flag in pairs(buttonFlags) do
            flag.Visible = code == I18N.Lang
        end
        for _, item in ipairs(rows) do
            item.label.Text = LANG_NAMES[I18N.Lang][item.code]
            fixFont(item.label)
        end
        paintRows()
    end
    win:_refresher(refresh)
    refresh()

    win:_connect(langButton.MouseEnter, function()
        tween(langButton, {BackgroundColor3 = win.Theme.Hover}, 0.12, "bg")
    end)
    win:_connect(langButton.MouseLeave, function()
        tween(langButton, {BackgroundColor3 = win.Theme.Panel}, 0.12, "bg")
    end)
    win:_connect(langButton.Activated, function()
        setOpen(not open)
    end)
    win:_connect(catcher.Activated, function()
        setOpen(false)
    end)
    for _, item in ipairs(rows) do
        win:_connect(item.row.MouseEnter, function()
            tween(item.row, {BackgroundColor3 = win.Theme.Hover}, 0.1, "bg")
        end)
        win:_connect(item.row.MouseLeave, function()
            tween(item.row, {BackgroundColor3 = item.code == I18N.Lang and win.Theme.Hover or win.Theme.Field}, 0.1, "bg")
        end)
        win:_connect(item.row.Activated, function()
            setOpen(false)
            Library:SetLanguage(item.code)
        end)
    end
    return langButton
end

local function refreshAllText()
    for _, window in ipairs(Library.Windows) do
        if window._i18nRefresh then
            window._i18nRefresh()
        end
    end
end

local refreshQueued = false
I18N.onTranslated = function()
    if refreshQueued then
        return
    end
    refreshQueued = true
    task.defer(function()
        refreshQueued = false
        refreshAllText()
    end)
end

-- ---- public language API ---------------------------------------------------------------
Library.Languages = LANGS

-- Library:SetLanguage("id" | "en" | "es" | "vi"[, persist])  (the choice is remembered unless persist == false)
function Library:SetLanguage(code, persist)
    code = type(code) == "string" and code:lower() or ""
    if not validLang(code) then
        return false
    end
    local changed = code ~= I18N.Lang
    I18N.Lang = code
    if persist ~= false then
        pcall(function()
            if writefile then
                ensureFolder()
                writefile(LANG_FILE, code)
            end
        end)
    end
    for _, window in ipairs(Library.Windows) do
        if window._applyLanguage then
            window._applyLanguage()
        end
    end
    if changed and type(Library.OnLanguageChanged) == "function" then
        task.spawn(Library.OnLanguageChanged, code)
    end
    return true
end

function Library:GetLanguage()
    return I18N.Lang
end

-- Library:Translate("Speed") -> text in the current language (or in `lang`)
function Library:Translate(text, lang)
    return I18N.translate(text, lang)
end

-- Library:AddTranslations({["Speed"] = {id = "Kecepatan", en = "Speed", es = "Velocidad", vi = "Tốc độ"}})
function Library:AddTranslations(entries)
    addEntries(entries)
    refreshAllText()
end

-- turn the online translation of unknown text on / off (the built-in dictionary + your own always work)
function Library:SetAutoTranslate(enabled)
    I18N.Auto = enabled ~= false
    if I18N.Auto then
        refreshAllText()
    end
end

function Library:AddTheme(name, theme)
    Library.Themes[name] = theme
end

-- transparency of the window panel: 0 = solid, 0.9 = almost glass
function Library:SetTransparency(value)
    value = math.clamp(tonumber(value) or 0, 0, 0.9)
    Library.Transparency = value
    for _, window in ipairs(Library.Windows) do
        window:SetTransparency(value)
    end
    return value
end

-- Library:GetTransparency() -> current value;  Library:GetTransparency(0.1) -> sets it (and returns it)
function Library:GetTransparency(value)
    if value ~= nil then
        return Library:SetTransparency(value)
    end
    return Library.Transparency
end

function Library:Destroy()
    for _, window in ipairs({table.unpack(Library.Windows)}) do
        window:Destroy()
    end
    table.clear(Library.Windows)
end

function Library:Notify(opts)
    local window = Library.Windows[1]
    if window then
        return window:Notify(opts)
    end
end

-- ============================================================
--  Window
-- ============================================================
local OPEN_TIME = 0.4
local CLOSE_TIME = 0.28
local SLIDE = 14        -- px the window travels while appearing / disappearing
local TOAST_SLIDE = 310 -- px the toasts travel from/to the right edge

function Library:CreateWindow(opts)
    opts = norm(opts)
    if opts.Language then
        Library:SetLanguage(opts.Language, false)
    end
    local win = setmetatable({}, WindowClass)
    win.Name = opts.Name or opts.Title or "NullUI"
    win.Tabs = {}
    win.Connections = {}
    win._binds = {}
    win._refreshers = {}
    win._toastOrder = 0
    win._token = 0
    win._showing = false
    win.Visible = true
    win.Destroyed = false
    win.Closing = false
    win.Flags = Library.Flags
    win._alpha = math.clamp(tonumber(opts.Transparency) or Library.Transparency or 0, 0, 0.9)
    win.ThemeName = type(opts.Theme) == "string" and opts.Theme or "Default"
    win.Theme = resolveTheme(opts.Theme or "Default")

    local sidebarWidth = opts.SidebarWidth or 160
    local topbarHeight = 64
    local guiParent = getGuiParent()

    for _, parent in ipairs({guiParent, player:WaitForChild("PlayerGui")}) do
        local old = parent:FindFirstChild("NullUI")
        if old then
            old:Destroy()
        end
    end

    local gui = create("ScreenGui", {
        Name = "NullUI",
        ResetOnSpawn = false,
        IgnoreGuiInset = true,
        DisplayOrder = 1500,
        ZIndexBehavior = Enum.ZIndexBehavior.Sibling,
        Parent = guiParent,
    })
    win.Gui = gui
    attachI18N(win, gui)

    -- Same structure as the template: root > shadow + card (4px inset) -------------
    local home = UDim2.fromScale(0.5, 0.5)
    local root = create("Frame", {
        Name = "Window",
        AnchorPoint = Vector2.new(0.5, 0.5),
        Position = home + UDim2.fromOffset(0, SLIDE),
        Size = opts.Size or UDim2.fromScale(0.8, 0.9),
        BackgroundTransparency = 1,
        Visible = false,
        ZIndex = 2,
        Parent = gui,
    })
    -- scales around the window center (AnchorPoint 0.5/0.5) for the open / close pop
    local rootScale = create("UIScale", {Scale = 1, Parent = root})
    local shadow = create("Frame", {
        Name = "Shadow", BackgroundColor3 = Color3.new(), BackgroundTransparency = 1, BorderSizePixel = 0,
        Position = UDim2.fromOffset(4, 7), Size = UDim2.new(1, -8, 1, -8), ZIndex = 2, Parent = root,
    }, {corner(12)})
    local card = create("Frame", {
        Name = "Card", BorderSizePixel = 0, BackgroundTransparency = 1,
        Position = UDim2.fromOffset(4, 4), Size = UDim2.new(1, -8, 1, -8), ZIndex = 3, Parent = root,
    }, {corner(12)})
    win:_bind(card, "BackgroundColor3", "Panel")
    local cardStroke = addStroke(win, card)
    cardStroke.Transparency = 1
    -- plain Frame (CanvasGroup made the text blurry), fade is done per element instead
    local body = create("Frame", {
        Name = "Body", BackgroundTransparency = 1, BorderSizePixel = 0,
        Size = UDim2.fromScale(1, 1), ZIndex = 4, Parent = card,
    })
    win.Main = card
    win._shadow = shadow

    local contentCache = {}

    -- keepCache: a show animation is still running, so the current values are half-faded.
    -- Reuse the values remembered earlier instead of remembering the half-faded ones.
    local function fadeContent(hidden, duration, instant, style, direction, keepCache)
        if hidden then
            local previous = keepCache and contentCache or {}
            local fresh = {}
            for _, descendant in ipairs(body:GetDescendants()) do
                local values = previous[descendant] or readFade(descendant)
                if values then
                    fresh[descendant] = values
                    local target = {}
                    for property in pairs(values) do
                        target[property] = 1
                    end
                    apply(descendant, target, not instant, duration, "fade", style, direction)
                end
            end
            contentCache = fresh
        else
            -- elements created while the window was minimized aren't in the cache yet: remember their
            -- real values and start them transparent so they fade in together with everything else
            for _, descendant in ipairs(body:GetDescendants()) do
                if not contentCache[descendant] then
                    local values = readFade(descendant)
                    if values then
                        contentCache[descendant] = values
                        for property in pairs(values) do
                            descendant[property] = 1
                        end
                    end
                end
            end
            for descendant, values in pairs(contentCache) do
                if descendant.Parent then
                    tween(descendant, values, duration, "fade", style, direction)
                end
            end
        end
    end

    local function fade(hidden, duration, instant, style, direction, keepCache)
        apply(card, {BackgroundTransparency = hidden and 1 or win._alpha}, not instant, duration, "fade", style, direction)
        apply(cardStroke, {Transparency = hidden and 1 or 0}, not instant, duration, "fade", style, direction)
        apply(shadow, {BackgroundTransparency = hidden and 1 or (0.65 + win._alpha * 0.35)}, not instant, duration, "fade", style, direction)
        fadeContent(hidden, duration, instant, style, direction, keepCache)
    end

    -- Topbar -------------------------------------------------------------------------
    local topbar = create("Frame", {
        Name = "Topbar", BackgroundTransparency = 1,
        Size = UDim2.new(1, 0, 0, topbarHeight), Parent = body,
    })
    local titleX = 24
    local windowIcon = resolveIcon(opts.Icon)
    if windowIcon then
        local img = create("ImageLabel", {
            BackgroundTransparency = 1, Image = windowIcon,
            Position = UDim2.fromOffset(24, 22), Size = UDim2.fromOffset(20, 20), Parent = topbar,
        })
        win:_bind(img, "ImageColor3", "Text")
        titleX = 54
    end
    local titleLabel = create("TextLabel", {
        Name = "Title", NoTr = not opts.TranslateTitle, BackgroundTransparency = 1, Text = win.Name,
        FontFace = FONT_MEDIUM, TextSize = 20, TextXAlignment = Enum.TextXAlignment.Left,
        TextTruncate = Enum.TextTruncate.AtEnd,
        Position = UDim2.fromOffset(titleX, 20), Size = UDim2.new(1, -(titleX + 90 + (opts.LanguageSelector == false and 0 or 64)), 0, 24), Parent = topbar,
    })
    win:_bind(titleLabel, "TextColor3", "Text")
    win.TitleLabel = titleLabel

    -- Close / minimize buttons: same as the template (24x24, corner 6, 12x1 lines)
    local function controlButton(kind, xOffset)
        local button = create("TextButton", {
            Text = "", AutoButtonColor = false, BorderSizePixel = 0,
            Position = UDim2.new(1, xOffset, 0, 20), Size = UDim2.fromOffset(24, 24), Parent = topbar,
        }, {corner(6)})
        win:_bind(button, "BackgroundColor3", "Panel")
        local lines = {}
        for _, rotation in ipairs(kind == "close" and {45, -45} or {0}) do
            local line = create("Frame", {
                AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromScale(0.5, 0.5),
                Size = UDim2.fromOffset(12, 1), BorderSizePixel = 0, Rotation = rotation,
                ZIndex = 2, Parent = button,
            })
            win:_bind(line, "BackgroundColor3", "Muted")
            table.insert(lines, line)
        end
        win:_connect(button.MouseEnter, function()
            tween(button, {BackgroundColor3 = win.Theme.Hover}, 0.12, "bg")
            for _, line in ipairs(lines) do
                tween(line, {BackgroundColor3 = win.Theme.Text}, 0.12, "bg")
            end
        end)
        win:_connect(button.MouseLeave, function()
            tween(button, {BackgroundColor3 = win.Theme.Panel}, 0.12, "bg")
            for _, line in ipairs(lines) do
                tween(line, {BackgroundColor3 = win.Theme.Muted}, 0.12, "bg")
            end
        end)
        return button
    end
    local closeButton = controlButton("close", -42)
    local minimizeButton = controlButton("minimize", -72)
    if opts.LanguageSelector ~= false then
        buildLanguageSelector(win, topbar, body)
    end
    function win._applyLanguage()
        if win.Destroyed then
            return
        end
        win._i18nRefresh()
        for _, refresh in ipairs(win._refreshers) do
            pcall(refresh)
        end
    end

    local topDivider = create("Frame", {
        BorderSizePixel = 0, Position = UDim2.fromOffset(0, topbarHeight),
        Size = UDim2.new(1, 0, 0, 1), Parent = body,
    })
    win:_bind(topDivider, "BackgroundColor3", "Border")

    -- Sidebar / content --------------------------------------------------------------
    local sideDivider = create("Frame", {
        BorderSizePixel = 0, Position = UDim2.fromOffset(sidebarWidth, topbarHeight + 1),
        Size = UDim2.new(0, 1, 1, -(topbarHeight + 1)), Parent = body,
    })
    win:_bind(sideDivider, "BackgroundColor3", "Border")

    local tabList = create("ScrollingFrame", {
        Name = "Tabs", BackgroundTransparency = 1, BorderSizePixel = 0, ScrollBarThickness = 0,
        Position = UDim2.fromOffset(0, topbarHeight + 1), Size = UDim2.new(0, sidebarWidth, 1, -(topbarHeight + 1)),
        CanvasSize = UDim2.new(), AutomaticCanvasSize = Enum.AutomaticSize.Y,
        ScrollingDirection = Enum.ScrollingDirection.Y, Parent = body,
    }, {listLayout(4), pad(12)})
    win._tabList = tabList

    local content = create("Frame", {
        Name = "Content", BackgroundTransparency = 1, ClipsDescendants = true,
        Position = UDim2.fromOffset(sidebarWidth + 1, topbarHeight + 1),
        Size = UDim2.new(1, -(sidebarWidth + 1), 1, -(topbarHeight + 1)), Parent = body,
    })
    win._content = content

    -- Toasts -------------------------------------------------------------------------
    win._toasts = create("Frame", {
        Name = "Toasts", BackgroundTransparency = 1, AnchorPoint = Vector2.new(1, 1),
        Position = UDim2.new(1, -16, 1, -16), Size = UDim2.new(0, 290, 1, -32), ZIndex = 10, Parent = gui,
    }, {create("UIListLayout", {
        Padding = UDim.new(0, 8), SortOrder = Enum.SortOrder.LayoutOrder,
        VerticalAlignment = Enum.VerticalAlignment.Bottom,
        HorizontalAlignment = Enum.HorizontalAlignment.Right,
    })})

    -- Floating open button (shown while minimized) -----------------------------------
    local floatButton = create("TextButton", {
        Name = "Open", Text = "", AutoButtonColor = false, BorderSizePixel = 0, Visible = false,
        Position = UDim2.fromOffset(20, 70), Size = UDim2.fromOffset(46, 46), ZIndex = 5, Parent = gui,
    }, {corner(12)})
    win:_bind(floatButton, "BackgroundColor3", "Panel")
    addStroke(win, floatButton)
    local floatImg = create("ImageLabel", {
        BackgroundTransparency = 1, Image = windowIcon or resolveIcon("menu") or "",
        AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromScale(0.5, 0.5),
        Size = UDim2.fromOffset(22, 22), Parent = floatButton,
    })
    win:_bind(floatImg, "ImageColor3", "Text")
    local floatScale = create("UIScale", {Scale = 1, Parent = floatButton})
    local floatCache = collectFade(floatButton)

    -- Behaviour ----------------------------------------------------------------------
    local dragMouse, dragFrom
    bindDrag(win, topbar, {
        Start = function(position)
            dragMouse = position
            dragFrom = root.Position
        end,
        Move = function(position)
            local delta = position - dragMouse
            root.Position = clampPosition(gui.AbsoluteSize, root.AbsoluteSize, root.AnchorPoint,
                UDim2.new(dragFrom.X.Scale, dragFrom.X.Offset + delta.X,
                    dragFrom.Y.Scale, dragFrom.Y.Offset + delta.Y), 120, 64)
        end,
        Finish = function()
            win._home = root.Position
        end,
    })

    local floatMoved = false
    local floatMouse, floatFrom
    bindDrag(win, floatButton, {
        Start = function(position)
            floatMoved = false
            floatMouse = position
            floatFrom = floatButton.Position
        end,
        Move = function(position)
            local delta = position - floatMouse
            if delta.Magnitude > 6 then
                floatMoved = true
            end
            floatButton.Position = clampPosition(gui.AbsoluteSize, floatButton.AbsoluteSize,
                floatButton.AnchorPoint,
                UDim2.new(floatFrom.X.Scale, floatFrom.X.Offset + delta.X,
                    floatFrom.Y.Scale, floatFrom.Y.Offset + delta.Y), 46, 46)
        end,
    })

    -- screen size changed (rotation, resize): pull the window / float button back on screen
    win:_connect(gui:GetPropertyChangedSignal("AbsoluteSize"), function()
        if not win._home then
            return
        end
        local screen = gui.AbsoluteSize
        win._home = clampPosition(screen, root.AbsoluteSize, root.AnchorPoint, win._home, 120, 64)
        if win.Visible and not win._showing then
            root.Position = win._home
        end
        floatButton.Position = clampPosition(screen, floatButton.AbsoluteSize, floatButton.AnchorPoint,
            floatButton.Position, 46, 46)
    end)

    win:_connect(minimizeButton.Activated, function()
        win:SetVisible(false)
    end)
    win:_connect(closeButton.Activated, function()
        win:Close()
    end)
    win:_connect(floatButton.Activated, function()
        if not floatMoved then
            win:SetVisible(true)
        end
    end)

    local toggleKey = opts.ToggleKey
    if toggleKey == nil then
        toggleKey = Enum.KeyCode.RightShift
    end
    if toggleKey then
        win:_connect(UserInputService.InputBegan, function(input, processed)
            if not processed and not win._capturing and input.KeyCode == toggleKey then
                win:Toggle()
            end
        end)
    end

    win._root = root
    win._float = floatButton
    win._fade = fade
    win._home = home
    Library.Windows[#Library.Windows + 1] = win

    -- ---- animations ------------------------------------------------------------------
    -- appear: fade-in + scale pop (Back Out) + slide up
    function win._playIn()
        win._token += 1
        local token = win._token
        win._showing = true
        if not root.Visible then
            root.Position = win._home + UDim2.fromOffset(0, SLIDE)
            rootScale.Scale = 0.92
            root.Visible = true
        end
        fade(false, 0.28, false, Enum.EasingStyle.Sine, Enum.EasingDirection.Out)
        tween(rootScale, {Scale = 1}, OPEN_TIME, "motion", Enum.EasingStyle.Back, Enum.EasingDirection.Out)
        tween(root, {Position = win._home}, OPEN_TIME, "motion", Enum.EasingStyle.Quart, Enum.EasingDirection.Out)
        task.delay(OPEN_TIME, function()
            if win._token == token then
                win._showing = false
            end
        end)
    end

    -- disappear: ease-IN curves, so the motion is visible for the whole duration
    function win._playOut(onDone)
        if win._closeLanguage then
            win._closeLanguage()
        end
        win._token += 1
        local token = win._token
        local keepCache = win._showing
        win._showing = false
        fade(true, CLOSE_TIME, false, Enum.EasingStyle.Sine, Enum.EasingDirection.In, keepCache)
        tween(rootScale, {Scale = 0.9}, CLOSE_TIME, "motion", Enum.EasingStyle.Quad, Enum.EasingDirection.In)
        tween(root, {Position = win._home + UDim2.fromOffset(0, SLIDE)}, CLOSE_TIME, "motion",
            Enum.EasingStyle.Quad, Enum.EasingDirection.In)
        task.delay(CLOSE_TIME + 0.02, function()
            if win.Destroyed or win._token ~= token then
                return
            end
            onDone()
        end)
    end

    -- floating open button: pops in / shrinks out
    function win._showFloat()
        floatButton.Visible = true
        setHiddenNow(floatCache)
        floatScale.Scale = 0.6
        tweenShown(floatCache, 0.25, Enum.EasingStyle.Sine, Enum.EasingDirection.Out)
        tween(floatScale, {Scale = 1}, 0.35, "motion", Enum.EasingStyle.Back, Enum.EasingDirection.Out)
    end

    function win._hideFloat()
        if not floatButton.Visible then
            return
        end
        tweenHidden(floatCache, 0.16, Enum.EasingStyle.Quad, Enum.EasingDirection.In)
        tween(floatScale, {Scale = 0.6}, 0.16, "motion", Enum.EasingStyle.Quad, Enum.EasingDirection.In)
        task.delay(0.17, function()
            if win.Visible and not win.Destroyed then
                floatButton.Visible = false
            end
        end)
    end

    -- open animation. Deferred so every element you create right after CreateWindow is part
    -- of the fade-in.
    task.defer(function()
        if win.Destroyed then
            return
        end

        -- built-in credits (turn off with CreateWindow({Credits = false}))
        if opts.Credits ~= false then
            local about = win:CreateTab({Name = "About", Icon = "info"})
            about:CreateCardLabel({
                Title = "Can you join?",
                Content = "By Coops, Website: https://coop-website.wasmer.app",
                Icon = "shield",
            })
            about:CreateButton({
                Name = "Copy Website Link",
                Icon = "link",
                ButtonText = "Copy",
                Callback = function()
                    if setclipboard then
                        setclipboard("https://coop-website.wasmer.app")
                        win:Notify({Title = "Copied!", Content = "Website link has been copied!", Duration = 2})
                    else
                        win:Notify({Title = "Failed", Content = "Executor lu nggak support setclipboard", Duration = 3})
                    end
                end,
            })
            task.delay(0.6, function()
                if not win.Destroyed then
                    win:Notify({Title = "Notify by Null", Content = "NullUI Created by Coops Team", Duration = 3})
                end
            end)
        end

        fade(true, 0, true)
        win._playIn()
    end)
    return win
end

function WindowClass:SetVisible(visible)
    if self.Destroyed or self.Closing or visible == self.Visible then
        return
    end
    self.Visible = visible
    if visible then
        self._hideFloat()
        self._playIn()
    else
        if not self._showing then
            self._home = self._root.Position
        end
        self._playOut(function()
            if self.Visible or self.Destroyed then
                return
            end
            self._root.Visible = false
            self._root.Position = self._home
            self._showFloat()
        end)
    end
end

function WindowClass:Toggle()
    self:SetVisible(not self.Visible)
end

function WindowClass:Close()
    if self.Destroyed or self.Closing then
        return
    end
    self.Closing = true
    if self.Visible then
        self._playOut(function()
            self:Destroy()
        end)
    else
        -- already minimized: just shrink the floating button away, then destroy
        self._hideFloat()
        task.delay(0.2, function()
            self:Destroy()
        end)
    end
end

function WindowClass:SetTransparency(value, animated)
    if self.Destroyed then
        return
    end
    value = math.clamp(tonumber(value) or 0, 0, 0.9)
    self._alpha = value
    -- only touch the panel while it is on screen; a hidden window picks the value up when it fades in
    if self.Visible and not self.Closing and self.Main and self.Main.Parent then
        apply(self.Main, {BackgroundTransparency = value}, animated ~= false, 0.2, "fade")
        if self._shadow then
            apply(self._shadow, {BackgroundTransparency = 0.65 + value * 0.35}, animated ~= false, 0.2, "fade")
        end
    end
    return value
end

function WindowClass:GetTransparency(value)
    if value ~= nil then
        return self:SetTransparency(value)
    end
    return self._alpha
end

function WindowClass:SetTitle(text)
    self.Name = text
    self.TitleLabel.Text = text
end

function WindowClass:SetTheme(theme)
    self.Theme = resolveTheme(theme)
    if type(theme) == "string" then
        self.ThemeName = theme
    end
    for index = #self._binds, 1, -1 do
        local entry = self._binds[index]
        if not entry[1]:IsDescendantOf(self.Gui) then
            table.remove(self._binds, index)
        else
            entry[1][entry[2]] = self.Theme[entry[3]]
        end
    end
    for _, refresh in ipairs(self._refreshers) do
        refresh()
    end
end

function WindowClass:GetTheme()
    return self.ThemeName
end

function WindowClass:Destroy()
    if self.Destroyed then
        return
    end
    self.Destroyed = true
    for _, connection in ipairs(self.Connections) do
        connection:Disconnect()
    end
    table.clear(self.Connections)
    self.Gui:Destroy()
    local index = table.find(Library.Windows, self)
    if index then
        table.remove(Library.Windows, index)
    end
end

-- ============================================================
--  Notify
--  enter: toast slides in from the right + fades in while the older toasts glide up
--  exit : toast slides out + fades out, then its slot collapses so the others glide down
-- ============================================================
function WindowClass:Notify(opts)
    opts = norm(opts, "Content")
    local win = self
    if win.Destroyed then
        return
    end
    local title = opts.Title or opts.Name or self.Name
    local text = opts.Content or opts.Text or opts.Description or ""
    local duration = opts.Duration or 4
    local iconId = resolveIcon(opts.Icon)

    self._toastOrder += 1

    -- holder = the slot in the list layout (its height is animated), toast = the visible card
    local holder = create("Frame", {
        Name = "ToastSlot", BackgroundTransparency = 1, BorderSizePixel = 0,
        Size = UDim2.fromOffset(290, 0),
        LayoutOrder = self._toastOrder, Parent = self._toasts,
    })
    local toast = create("Frame", {
        Name = "Toast", BorderSizePixel = 0,
        Size = UDim2.new(1, 0, 0, 0), AutomaticSize = Enum.AutomaticSize.Y,
        Position = UDim2.fromOffset(TOAST_SLIDE, 0), Parent = holder,
    }, {corner(12)})
    win:_bind(toast, "BackgroundColor3", "Panel")
    addStroke(win, toast)

    local left = 14
    if iconId then
        local img = create("ImageLabel", {
            BackgroundTransparency = 1, Image = iconId,
            Position = UDim2.fromOffset(14, 14), Size = UDim2.fromOffset(18, 18), Parent = toast,
        })
        win:_bind(img, "ImageColor3", "Text")
        left = 44
    end
    local inner = create("Frame", {
        BackgroundTransparency = 1, Size = UDim2.new(1, 0, 0, 0), AutomaticSize = Enum.AutomaticSize.Y, Parent = toast,
    }, {listLayout(3), pad(left, 14, 13, 13)})
    local titleLabel = create("TextLabel", {
        BackgroundTransparency = 1, Text = title, FontFace = FONT_MEDIUM, TextSize = 14,
        TextXAlignment = Enum.TextXAlignment.Left, TextWrapped = true, LayoutOrder = 1,
        Size = UDim2.new(1, 0, 0, 0), AutomaticSize = Enum.AutomaticSize.Y, Parent = inner,
    })
    win:_bind(titleLabel, "TextColor3", "Text")
    if text ~= "" then
        local bodyLabel = create("TextLabel", {
            BackgroundTransparency = 1, Text = text, FontFace = FONT, TextSize = 13,
            TextXAlignment = Enum.TextXAlignment.Left, TextWrapped = true, LayoutOrder = 2,
            Size = UDim2.new(1, 0, 0, 0), AutomaticSize = Enum.AutomaticSize.Y, Parent = inner,
        })
        win:_bind(bodyLabel, "TextColor3", "Muted")
    end

    -- start fully transparent (same frame as creation, so there is no flash)
    local cache = collectFade(toast)
    setHiddenNow(cache)

--[[
    NullUI  v1.1.0
    Roblox UI library (Delta friendly) - styled 1:1 after the popup template
    (Panel 24 / Field 17 / Border 44, UICorner 12-8-7-6, BuilderSans, Quart Out tweens).
    Docs + examples: see NullUI_Example.lua

    v1.0.2:
      - Window close (X) now has a real animation (fade + scale + slide, ~0.28s, ease-in)
      - Minimize (-) uses the same animation, floating open button pops in/out
      - Notify slides in from the right, fades in, and older toasts glide up smoothly;
        exit slides out + collapses so the other toasts glide down smoothly

    v1.3.0:
      - NEW  Language selector (top right, next to minimize): Indonesia / English / Espanol / Vietnam,
             each with its flag. ALL text switches language: library texts, tab / element names,
             dropdown options, slider suffix, placeholders, notifications, ...
             * built-in dictionary (id / en / es / vi) + your own:
               Library:AddTranslations({["Speed"] = {id = "Kecepatan", en = "Speed", es = "Velocidad", vi = "Tốc độ"}})
             * text that is not in a dictionary is translated online (Google) once and cached in workspace/NullUI/
               (turn off: Library:SetAutoTranslate(false))
             * first language = saved choice > Roblox language of the player > English
             * Library:SetLanguage("id"), Library:GetLanguage(), Library:Translate(text), Library.OnLanguageChanged
             * CreateWindow({Language = "es", LanguageSelector = false, TranslateTitle = true})
             * keep a text as it is: give the instance the attribute NoTr
             * es / vi use BuilderSans (NullSans has no accents): Library.DiacriticFallback = false to disable

    v1.2.0:
      - NEW  Custom font "NullSans" Regular + Medium (TTF from GitHub). Downloaded once, cached in workspace/NullUI/,
             falls back to BuilderSans if the executor can't do writefile / getcustomasset.
             Turn off with  getgenv().NullUICustomFont = false  before loading.
      - NEW  Library:SetTransparency(0.1) / Library:GetTransparency() and
             Window:SetTransparency(0.1) / CreateWindow({Transparency = 0.1})
             (transparency of the window panel, 0 = solid, max 0.9)

    v1.1.0:
      - NEW  Tab:CreateVideo (+ VideoOptions): URL / YouTube / rbxassetid / local file, play / pause,
             seek + skip, clip ranges (DurationTime), sound on/off + volume, loop, progress bar
      - NEW  Tab:CreateInput (TextBox), Tab:CreateKeybind, Tab:CreateSection, Tab:CreateDivider
      - FIX  window + floating button can no longer be dragged off-screen (also re-clamped when the
             screen size changes)
      - FIX  elements created while the window is minimized now fade in with everything else
      - Built-in credits (About tab + toast) are still on by default; turn them off with
        CreateWindow({Credits = false})
]]

local Players = game:GetService("Players")
local TweenService = game:GetService("TweenService")
local UserInputService = game:GetService("UserInputService")
local RunService = game:GetService("RunService")
local HttpService = game:GetService("HttpService")

local player = Players.LocalPlayer
local env = (getgenv and getgenv()) or _G

if env.NullUI and type(env.NullUI.Destroy) == "function" then
    pcall(function()
        env.NullUI:Destroy()
    end)
end

-- Lucide icon table (name -> rbxassetid)
local Icons = (function()
return {
    ["CD"] = "rbxassetid://7734110220",
    ["activity"] = "rbxassetid://7733655755",
    ["airplay"] = "rbxassetid://7733655834",
    ["alarm-check"] = "rbxassetid://7733655912",
    ["alarm-clock-off"] = "rbxassetid://7733656003",
    ["alarm-clock"] = "rbxassetid://7733656100",
    ["alarm-minus"] = "rbxassetid://7733656164",
    ["alarm-plus"] = "rbxassetid://7733658066",
    ["album"] = "rbxassetid://7733658133",
    ["alert-circle"] = "rbxassetid://7733658271",
    ["alert-octagon"] = "rbxassetid://7733658335",
    ["alert-triangle"] = "rbxassetid://7733658504",
    ["align-center-horizontal"] = "rbxassetid://8997380477",
    ["align-center-vertical"] = "rbxassetid://8997380737",
    ["align-center"] = "rbxassetid://7733909776",
    ["align-end-horizontal"] = "rbxassetid://8997380820",
    ["align-end-vertical"] = "rbxassetid://8997380907",
    ["align-horizonal-distribute-center"] = "rbxassetid://8997381028",
    ["align-horizonal-distribute-end"] = "rbxassetid://8997381144",
    ["align-horizonal-distribute-start"] = "rbxassetid://8997381290",
    ["align-horizontal-justify-center"] = "rbxassetid://8997381461",
    ["align-horizontal-justify-end"] = "rbxassetid://8997381549",
    ["align-horizontal-justify-start"] = "rbxassetid://8997381652",
    ["align-horizontal-space-around"] = "rbxassetid://8997381738",
    ["align-horizontal-space-between"] = "rbxassetid://8997381854",
    ["align-justify"] = "rbxassetid://7733661326",
    ["align-left"] = "rbxassetid://7733911357",
    ["align-right"] = "rbxassetid://7733663582",
    ["align-start-horizontal"] = "rbxassetid://8997381965",
    ["align-start-vertical"] = "rbxassetid://8997382085",
    ["align-vertical-distribute-center"] = "rbxassetid://8997382212",
    ["align-vertical-distribute-end"] = "rbxassetid://8997382326",
    ["align-vertical-distribute-start"] = "rbxassetid://8997382428",
    ["align-vertical-justify-center"] = "rbxassetid://8997382502",
    ["align-vertical-justify-end"] = "rbxassetid://8997382584",
    ["align-vertical-justify-start"] = "rbxassetid://8997382639",
    ["align-vertical-space-around"] = "rbxassetid://8997382708",
    ["align-vertical-space-between"] = "rbxassetid://8997382793",
    ["anchor"] = "rbxassetid://7733911490",
    ["aperture"] = "rbxassetid://7733666258",
    ["archive"] = "rbxassetid://7733911621",
    ["arrow-big-down"] = "rbxassetid://7733668653",
    ["arrow-big-left"] = "rbxassetid://7733911731",
    ["arrow-big-right"] = "rbxassetid://7733671493",
    ["arrow-big-up"] = "rbxassetid://7733671663",
    ["arrow-down-circle"] = "rbxassetid://7733671763",
    ["arrow-down-left"] = "rbxassetid://7733672282",
    ["arrow-down-right"] = "rbxassetid://7733672831",
    ["arrow-down"] = "rbxassetid://7733672933",
    ["arrow-left-circle"] = "rbxassetid://7733673056",
    ["arrow-left-right"] = "rbxassetid://8997382869",
    ["arrow-left"] = "rbxassetid://7733673136",
    ["arrow-right-circle"] = "rbxassetid://7733673229",
    ["arrow-right"] = "rbxassetid://7733673345",
    ["arrow-up-circle"] = "rbxassetid://7733673466",
    ["arrow-up-left"] = "rbxassetid://7733673539",
    ["arrow-up-right"] = "rbxassetid://7733673646",
    ["arrow-up"] = "rbxassetid://7733673717",
    ["asterisk"] = "rbxassetid://7733673800",
    ["at-sign"] = "rbxassetid://7733673907",
    ["award"] = "rbxassetid://7733673987",
    ["axe"] = "rbxassetid://7733674079",
    ["banknote"] = "rbxassetid://7733674153",
    ["bar-chart-2"] = "rbxassetid://7733674239",
    ["bar-chart"] = "rbxassetid://7733674319",
    ["battery-charging"] = "rbxassetid://7733674402",
    ["battery-full"] = "rbxassetid://7733674503",
    ["battery-low"] = "rbxassetid://7733674589",
    ["battery-medium"] = "rbxassetid://7733674731",
    ["battery"] = "rbxassetid://7733674820",
    ["beaker"] = "rbxassetid://7733674922",
    ["bell-minus"] = "rbxassetid://7733675028",
    ["bell-off"] = "rbxassetid://7733675107",
    ["bell-plus"] = "rbxassetid://7733675181",
    ["bell-ring"] = "rbxassetid://7733675275",
    ["bell"] = "rbxassetid://7733911828",
    ["bike"] = "rbxassetid://7733678330",
    ["binary"] = "rbxassetid://7733678388",
    ["bluetooth-connected"] = "rbxassetid://7734110952",
    ["bluetooth-off"] = "rbxassetid://7733914252",
    ["bluetooth-searching"] = "rbxassetid://7733914320",
    ["bluetooth"] = "rbxassetid://7733687147",
    ["bold"] = "rbxassetid://7733687211",
    ["book-open"] = "rbxassetid://7733687281",
    ["book"] = "rbxassetid://7733914390",
    ["bookmark-minus"] = "rbxassetid://7733689754",
    ["bookmark-plus"] = "rbxassetid://7734111084",
    ["bookmark"] = "rbxassetid://7733692043",
    ["bot"] = "rbxassetid://7733916988",
    ["box-select"] = "rbxassetid://7733696665",
    ["box"] = "rbxassetid://7733917120",
    ["briefcase"] = "rbxassetid://7733919017",
    ["brush"] = "rbxassetid://7733701455",
    ["bug"] = "rbxassetid://7733701545",
    ["building"] = "rbxassetid://7733701625",
    ["bus"] = "rbxassetid://7733701715",
    ["calculator"] = "rbxassetid://7733919105",
    ["calendar"] = "rbxassetid://7733919198",
    ["camera-off"] = "rbxassetid://7733919260",
    ["camera"] = "rbxassetid://7733708692",
    ["car"] = "rbxassetid://7733708835",
    ["carrot"] = "rbxassetid://8997382987",
    ["cast"] = "rbxassetid://7733919326",
    ["charge"] = "rbxassetid://8997383136",
    ["check-circle-2"] = "rbxassetid://7733710700",
    ["check-circle"] = "rbxassetid://7733919427",
    ["check-square"] = "rbxassetid://7733919526",
    ["check"] = "rbxassetid://7733715400",
    ["chevron-down"] = "rbxassetid://7733717447",
    ["chevron-first"] = "rbxassetid://8997383275",
    ["chevron-last"] = "rbxassetid://8997383390",
    ["chevron-left"] = "rbxassetid://7733717651",
    ["chevron-right"] = "rbxassetid://7733717755",
    ["chevron-up"] = "rbxassetid://7733919605",
    ["chevrons-down-up"] = "rbxassetid://7733720483",
    ["chevrons-down"] = "rbxassetid://7733720604",
    ["chevrons-left"] = "rbxassetid://7733720701",
    ["chevrons-right"] = "rbxassetid://7733919682",
    ["chevrons-up-down"] = "rbxassetid://7733723321",
    ["chevrons-up"] = "rbxassetid://7733723433",
    ["chrome"] = "rbxassetid://7733919783",
    ["circle-slashed"] = "rbxassetid://8997383530",
    ["circle"] = "rbxassetid://7733919881",
    ["clipboard-check"] = "rbxassetid://7733919947",
    ["clipboard-copy"] = "rbxassetid://7733920037",
    ["clipboard-list"] = "rbxassetid://7733920117",
    ["clipboard-x"] = "rbxassetid://7733734668",
    ["clipboard"] = "rbxassetid://7733734762",
    ["clock-1"] = "rbxassetid://8997383694",
    ["clock-10"] = "rbxassetid://8997383876",
    ["clock-11"] = "rbxassetid://8997384034",
    ["clock-12"] = "rbxassetid://8997384150",
    ["clock-2"] = "rbxassetid://8997384295",
    ["clock-3"] = "rbxassetid://8997384456",
    ["clock-4"] = "rbxassetid://8997384603",
    ["clock-5"] = "rbxassetid://8997384798",
    ["clock-6"] = "rbxassetid://8997384977",
    ["clock-7"] = "rbxassetid://8997385147",
    ["clock-8"] = "rbxassetid://8997385352",
    ["clock-9"] = "rbxassetid://8997385485",
    ["clock"] = "rbxassetid://7733734848",
    ["cloud-drizzle"] = "rbxassetid://7733920226",
    ["cloud-fog"] = "rbxassetid://7733920317",
    ["cloud-hail"] = "rbxassetid://7733920444",
    ["cloud-lightning"] = "rbxassetid://7733741741",
    ["cloud-moon"] = "rbxassetid://7733920519",
    ["cloud-off"] = "rbxassetid://7733745572",
    ["cloud-rain-wind"] = "rbxassetid://7733746456",
    ["cloud-rain"] = "rbxassetid://7733746651",
    ["cloud-snow"] = "rbxassetid://7733746798",
    ["cloud-sun"] = "rbxassetid://7733746880",
    ["cloud"] = "rbxassetid://7733746980",
    ["cloudy"] = "rbxassetid://7733747106",
    ["clover"] = "rbxassetid://7733747233",
    ["code-2"] = "rbxassetid://7733920644",
    ["code"] = "rbxassetid://7733749837",
    ["codepen"] = "rbxassetid://7733920768",
    ["codesandbox"] = "rbxassetid://7733752575",
    ["coffee"] = "rbxassetid://7733752630",
    ["coins"] = "rbxassetid://7743866529",
    ["columns"] = "rbxassetid://7733757178",
    ["command"] = "rbxassetid://7733924046",
    ["compass"] = "rbxassetid://7733924216",
    ["contact"] = "rbxassetid://7743866666",
    ["contrast"] = "rbxassetid://7733764005",
    ["cookie"] = "rbxassetid://8997385628",
    ["copy"] = "rbxassetid://7733764083",
    ["copyleft"] = "rbxassetid://7733764196",
    ["copyright"] = "rbxassetid://7733764275",
    ["corner-down-left"] = "rbxassetid://7733764327",
    ["corner-down-right"] = "rbxassetid://7733764385",
    ["corner-left-down"] = "rbxassetid://7733764448",
    ["corner-left-up"] = "rbxassetid://7733764536",
    ["corner-right-down"] = "rbxassetid://7733764605",
    ["corner-right-up"] = "rbxassetid://7733764680",
    ["corner-up-left"] = "rbxassetid://7733764800",
    ["corner-up-right"] = "rbxassetid://7733764915",
    ["cpu"] = "rbxassetid://7733765045",
    ["crop"] = "rbxassetid://7733765140",
    ["cross"] = "rbxassetid://7733765224",
    ["crosshair"] = "rbxassetid://7733765307",
    ["crown"] = "rbxassetid://7733765398",
    ["currency"] = "rbxassetid://7733765592",
    ["database"] = "rbxassetid://7743866778",
    ["delete"] = "rbxassetid://7733768142",
    ["divide-circle"] = "rbxassetid://7733769152",
    ["divide-square"] = "rbxassetid://7733769261",
    ["divide"] = "rbxassetid://7733769365",
    ["dollar-sign"] = "rbxassetid://7733770599",
    ["download-cloud"] = "rbxassetid://7733770689",
    ["download"] = "rbxassetid://7733770755",
    ["dribbble"] = "rbxassetid://7733770843",
    ["droplet"] = "rbxassetid://7733770982",
    ["droplets"] = "rbxassetid://7733771078",
    ["drumstick"] = "rbxassetid://8997385789",
    ["edit-2"] = "rbxassetid://7733771217",
    ["edit-3"] = "rbxassetid://7733771361",
    ["edit"] = "rbxassetid://7733771472",
    ["egg"] = "rbxassetid://8997385940",
    ["electricity-off"] = "rbxassetid://7733771563",
    ["electricity"] = "rbxassetid://7733771628",
    ["equal-not"] = "rbxassetid://7733771726",
    ["equal"] = "rbxassetid://7733771811",
    ["euro"] = "rbxassetid://7733771891",
    ["expand"] = "rbxassetid://7733771982",
    ["external-link"] = "rbxassetid://7743866903",
    ["eye-off"] = "rbxassetid://7733774495",
    ["eye"] = "rbxassetid://7733774602",
    ["fast-forward"] = "rbxassetid://7743867090",
    ["feather"] = "rbxassetid://7733777166",
    ["figma"] = "rbxassetid://7743867310",
    ["file-check-2"] = "rbxassetid://7733779610",
    ["file-check"] = "rbxassetid://7733779668",
    ["file-code"] = "rbxassetid://7733779730",
    ["file-digit"] = "rbxassetid://7733935829",
    ["file-input"] = "rbxassetid://7733935917",
    ["file-minus-2"] = "rbxassetid://7733936010",
    ["file-minus"] = "rbxassetid://7733936115",
    ["file-output"] = "rbxassetid://7733788742",
    ["file-plus-2"] = "rbxassetid://7733788816",
    ["file-plus"] = "rbxassetid://7733788885",
    ["file-search"] = "rbxassetid://7733788966",
    ["file-text"] = "rbxassetid://7733789088",
    ["file-x-2"] = "rbxassetid://7743867554",
    ["file-x"] = "rbxassetid://7733938136",
    ["file"] = "rbxassetid://7733793319",
    ["files"] = "rbxassetid://7743867811",
    ["film"] = "rbxassetid://7733942579",
    ["filter"] = "rbxassetid://7733798407",
    ["flag-triangle-left"] = "rbxassetid://7733798509",
    ["flag-triangle-right"] = "rbxassetid://7733798634",
    ["flag"] = "rbxassetid://7733798691",
    ["flame"] = "rbxassetid://7733798747",
    ["flashlight-off"] = "rbxassetid://7733798799",
    ["flashlight"] = "rbxassetid://7733798851",
    ["flask-conical"] = "rbxassetid://7733798901",
    ["flask-round"] = "rbxassetid://7733798957",
    ["folder-minus"] = "rbxassetid://7733799022",
    ["folder-open"] = "rbxassetid://8997386062",
    ["folder-plus"] = "rbxassetid://7733799092",
    ["folder"] = "rbxassetid://7733799185",
    ["form-input"] = "rbxassetid://7733799275",
    ["forward"] = "rbxassetid://7733799371",
    ["framer"] = "rbxassetid://7733799486",
    ["frown"] = "rbxassetid://7733799591",
    ["function-square"] = "rbxassetid://7733799682",
    ["gamepad-2"] = "rbxassetid://7733799795",
    ["gamepad"] = "rbxassetid://7733799901",
    ["gauge"] = "rbxassetid://7733799969",
    ["gavel"] = "rbxassetid://7733800044",
    ["gem"] = "rbxassetid://7733942651",
    ["ghost"] = "rbxassetid://7743868000",
    ["gift-card"] = "rbxassetid://7733945018",
    ["gift"] = "rbxassetid://7733946818",
    ["git-branch-plus"] = "rbxassetid://7743868200",
    ["git-branch"] = "rbxassetid://7733949149",
    ["git-commit"] = "rbxassetid://7743868360",
    ["git-merge"] = "rbxassetid://7733952195",
    ["git-pull-request"] = "rbxassetid://7733952287",
    ["github"] = "rbxassetid://7733954058",
    ["gitlab"] = "rbxassetid://7733954246",
    ["glasses"] = "rbxassetid://7733954403",
    ["globe-2"] = "rbxassetid://7733954611",
    ["globe"] = "rbxassetid://7733954760",
    ["grab"] = "rbxassetid://7733954884",
    ["graduation-cap"] = "rbxassetid://7733955058",
    ["grid"] = "rbxassetid://7733955179",
    ["grip-horizontal"] = "rbxassetid://7733955302",
    ["grip-vertical"] = "rbxassetid://7733955410",
    ["hammer"] = "rbxassetid://7733955511",
    ["hand-metal"] = "rbxassetid://7733955664",
    ["hand"] = "rbxassetid://7733955740",
    ["hard-drive"] = "rbxassetid://7733955793",
    ["hard-hat"] = "rbxassetid://7733955850",
    ["hash"] = "rbxassetid://7733955906",
    ["haze"] = "rbxassetid://7733955969",
    ["headphones"] = "rbxassetid://7733956063",
    ["heart"] = "rbxassetid://7733956134",
    ["help-circle"] = "rbxassetid://7733956210",
    ["hexagon"] = "rbxassetid://7743868527",
    ["highlighter"] = "rbxassetid://7743868648",
    ["history"] = "rbxassetid://7733960880",
    ["home"] = "rbxassetid://7733960981",
    ["image-minus"] = "rbxassetid://7733963797",
    ["image-off"] = "rbxassetid://7733963907",
    ["image-plus"] = "rbxassetid://7733964016",
    ["image"] = "rbxassetid://7733964126",
    ["import"] = "rbxassetid://7733964240",
    ["inbox"] = "rbxassetid://7733964370",
    ["indent"] = "rbxassetid://7733964452",
    ["indian-rupee"] = "rbxassetid://7733964536",
    ["infinity"] = "rbxassetid://7733964640",
    ["info"] = "rbxassetid://7733964719",
    ["inspect"] = "rbxassetid://7733964808",
    ["italic"] = "rbxassetid://7733964917",
    ["jersey-pound"] = "rbxassetid://7733965029",
    ["key"] = "rbxassetid://7733965118",
    ["landmark"] = "rbxassetid://7733965184",
    ["languages"] = "rbxassetid://7733965249",
    ["laptop-2"] = "rbxassetid://7733965313",
    ["laptop"] = "rbxassetid://7733965386",
    ["lasso-select"] = "rbxassetid://7743868832",
    ["lasso"] = "rbxassetid://7733967892",
    ["layers"] = "rbxassetid://7743868936",
    ["layout-dashboard"] = "rbxassetid://7733970318",
    ["layout-grid"] = "rbxassetid://7733970390",
    ["layout-list"] = "rbxassetid://7733970442",
    ["layout-template"] = "rbxassetid://7733970494",
    ["layout"] = "rbxassetid://7733970543",
    ["library"] = "rbxassetid://7743869054",
    ["life-buoy"] = "rbxassetid://7733973479",
    ["lightbulb-off"] = "rbxassetid://7733975123",
    ["lightbulb"] = "rbxassetid://7733975185",
    ["link-2-off"] = "rbxassetid://7733975283",
    ["link-2"] = "rbxassetid://7743869163",
    ["link"] = "rbxassetid://7733978098",
    ["list-checks"] = "rbxassetid://7743869317",
    ["list-minus"] = "rbxassetid://7733980795",
    ["list-ordered"] = "rbxassetid://7743869411",
    ["list-plus"] = "rbxassetid://7733984995",
    ["list-x"] = "rbxassetid://7743869517",
    ["list"] = "rbxassetid://7743869612",
    ["loader-2"] = "rbxassetid://7733989869",
    ["loader"] = "rbxassetid://7733992358",
    ["locate-fixed"] = "rbxassetid://7733992424",
    ["locate"] = "rbxassetid://7733992469",
    ["lock"] = "rbxassetid://7733992528",
    ["log-in"] = "rbxassetid://7733992604",
    ["log-out"] = "rbxassetid://7733992677",
    ["mail"] = "rbxassetid://7733992732",
    ["map-pin"] = "rbxassetid://7733992789",
    ["map"] = "rbxassetid://7733992829",
    ["maximize-2"] = "rbxassetid://7733992901",
    ["maximize"] = "rbxassetid://7733992982",
    ["megaphone"] = "rbxassetid://7733993049",
    ["meh"] = "rbxassetid://7733993147",
    ["menu"] = "rbxassetid://7733993211",
    ["message-circle"] = "rbxassetid://7733993311",
    ["message-square"] = "rbxassetid://7733993369",
    ["mic-off"] = "rbxassetid://7743869714",
    ["mic"] = "rbxassetid://7743869805",
    ["minimize-2"] = "rbxassetid://7733997870",
    ["minimize"] = "rbxassetid://7733997941",
    ["minus-circle"] = "rbxassetid://7733998053",
    ["minus-square"] = "rbxassetid://7743869899",
    ["minus"] = "rbxassetid://7734000129",
    ["monitor-off"] = "rbxassetid://7734000184",
    ["monitor-speaker"] = "rbxassetid://7743869988",
    ["monitor"] = "rbxassetid://7734002839",
    ["moon"] = "rbxassetid://7743870134",
    ["more-horizontal"] = "rbxassetid://7734006080",
    ["more-vertical"] = "rbxassetid://7734006187",
    ["mountain-snow"] = "rbxassetid://7743870286",
    ["mountain"] = "rbxassetid://7734008868",
    ["mouse-pointer-2"] = "rbxassetid://7734010405",
    ["mouse-pointer-click"] = "rbxassetid://7734010488",
    ["mouse-pointer"] = "rbxassetid://7743870392",
    ["move-diagonal-2"] = "rbxassetid://7734013178",
    ["move-diagonal"] = "rbxassetid://7743870505",
    ["move-horizontal"] = "rbxassetid://7734016210",
    ["move-vertical"] = "rbxassetid://7743870608",
    ["move"] = "rbxassetid://7743870731",
    ["music"] = "rbxassetid://7734020554",
    ["navigation-2"] = "rbxassetid://7734020942",
    ["navigation"] = "rbxassetid://7734020989",
    ["network"] = "rbxassetid://7734021047",
    ["no_entry"] = "rbxassetid://7734021118",
    ["octagon"] = "rbxassetid://7734021165",
    ["on-charge"] = "rbxassetid://7734021231",
    ["option"] = "rbxassetid://7734021300",
    ["outdent"] = "rbxassetid://7734021384",
    ["package-check"] = "rbxassetid://8997386143",
    ["package-minus"] = "rbxassetid://8997386266",
    ["package-plus"] = "rbxassetid://8997386355",
    ["package-search"] = "rbxassetid://8997386448",
    ["package-x"] = "rbxassetid://8997386545",
    ["package"] = "rbxassetid://7734021469",
    ["palette"] = "rbxassetid://7734021595",
    ["paperclip"] = "rbxassetid://7734021680",
    ["pause-circle"] = "rbxassetid://7734021767",
    ["pause-octagon"] = "rbxassetid://7734021827",
    ["pause"] = "rbxassetid://7734021897",
    ["pen-tool"] = "rbxassetid://7734022041",
    ["pencil"] = "rbxassetid://7734022107",
    ["percent"] = "rbxassetid://7743870852",
    ["person-standing"] = "rbxassetid://7743871002",
    ["phone-call"] = "rbxassetid://7734027264",
    ["phone-forwarded"] = "rbxassetid://7734027345",
    ["phone-incoming"] = "rbxassetid://7743871120",
    ["phone-missed"] = "rbxassetid://7734029465",
    ["phone-off"] = "rbxassetid://7734029534",
    ["phone-outgoing"] = "rbxassetid://7743871253",
    ["phone"] = "rbxassetid://7734032056",
    ["pie-chart"] = "rbxassetid://7734034378",
    ["piggy-bank"] = "rbxassetid://7734034513",
    ["pin"] = "rbxassetid://8997386648",
    ["pipette"] = "rbxassetid://7743871384",
    ["plane"] = "rbxassetid://7734037723",
    ["play-circle"] = "rbxassetid://7734037784",
    ["play"] = "rbxassetid://7743871480",
    ["plus-circle"] = "rbxassetid://7734040271",
    ["plus-square"] = "rbxassetid://7734040369",
    ["plus"] = "rbxassetid://7734042071",
    ["pocket"] = "rbxassetid://7734042139",
    ["podcast"] = "rbxassetid://7734042234",
    ["pointer"] = "rbxassetid://7734042307",
    ["pound-sterling"] = "rbxassetid://7734042354",
    ["power-off"] = "rbxassetid://7734042423",
    ["power"] = "rbxassetid://7734042493",
    ["printer"] = "rbxassetid://7734042580",
    ["qr-code"] = "rbxassetid://7743871575",
    ["quote"] = "rbxassetid://7734045100",
    ["radio-receiver"] = "rbxassetid://7734045155",
    ["radio"] = "rbxassetid://7743871662",
    ["redo"] = "rbxassetid://7743871739",
    ["refresh-ccw"] = "rbxassetid://7734050715",
    ["refresh-cw"] = "rbxassetid://7734051052",
    ["regex"] = "rbxassetid://7734051188",
    ["repeat-1"] = "rbxassetid://7734051342",
    ["repeat"] = "rbxassetid://7734051454",
    ["reply-all"] = "rbxassetid://7734051524",
    ["reply"] = "rbxassetid://7734051594",
    ["rewind"] = "rbxassetid://7734051670",
    ["rocking-chair"] = "rbxassetid://7734051769",
    ["rotate-ccw"] = "rbxassetid://7734051861",
    ["rotate-cw"] = "rbxassetid://7734051957",
    ["rss"] = "rbxassetid://7734052075",
    ["ruler"] = "rbxassetid://7734052157",
    ["russian-ruble"] = "rbxassetid://7734052248",
    ["save"] = "rbxassetid://7734052335",
    ["scale"] = "rbxassetid://7734052454",
    ["scan-line"] = "rbxassetid://8997386772",
    ["scan"] = "rbxassetid://8997386861",
    ["scissors"] = "rbxassetid://7734052570",
    ["screen-share-off"] = "rbxassetid://7734052653",
    ["screen-share"] = "rbxassetid://7734052814",
    ["search"] = "rbxassetid://7734052925",
    ["send"] = "rbxassetid://7734053039",
    ["separator-horizontal"] = "rbxassetid://7734053146",
    ["separator-vertical"] = "rbxassetid://7734053213",
    ["server-crash"] = "rbxassetid://7734053281",
    ["server-off"] = "rbxassetid://7734053361",
    ["server"] = "rbxassetid://7734053426",
    ["settings-2"] = "rbxassetid://8997386997",
    ["settings"] = "rbxassetid://7734053495",
    ["share-2"] = "rbxassetid://7734053595",
    ["share"] = "rbxassetid://7734053697",
    ["sheet"] = "rbxassetid://7743871876",
    ["shield-alert"] = "rbxassetid://7734056326",
    ["shield-check"] = "rbxassetid://7734056411",
    ["shield-close"] = "rbxassetid://7734056470",
    ["shield-off"] = "rbxassetid://7734056540",
    ["shield"] = "rbxassetid://7734056608",
    ["shirt"] = "rbxassetid://7734056672",
    ["shopping-bag"] = "rbxassetid://7734056747",
    ["shopping-cart"] = "rbxassetid://7734056813",
    ["shovel"] = "rbxassetid://7734056878",
    ["shrink"] = "rbxassetid://7734056971",
    ["shuffle"] = "rbxassetid://7734057059",
    ["sidebar-close"] = "rbxassetid://7734058092",
    ["sidebar-open"] = "rbxassetid://7734058165",
    ["sidebar"] = "rbxassetid://7734058260",
    ["sigma"] = "rbxassetid://7734058345",
    ["signal-high"] = "rbxassetid://8997387110",
    ["signal-low"] = "rbxassetid://8997387189",
    ["signal-medium"] = "rbxassetid://8997387319",
    ["signal-zero"] = "rbxassetid://8997387434",
    ["signal"] = "rbxassetid://8997387546",
    ["skip-back"] = "rbxassetid://7734058404",
    ["skip-forward"] = "rbxassetid://7734058495",
    ["skull"] = "rbxassetid://7734058599",
    ["slash"] = "rbxassetid://8997387644",
    ["sliders"] = "rbxassetid://7734058803",
    ["smartphone-charging"] = "rbxassetid://7734058894",
    ["smartphone"] = "rbxassetid://7734058979",
    ["smile"] = "rbxassetid://7734059095",
    ["snowflake"] = "rbxassetid://7734059180",
    ["sort-asc"] = "rbxassetid://7734060715",
    ["sort-desc"] = "rbxassetid://7743871973",
    ["speaker"] = "rbxassetid://7734063416",
    ["sprout"] = "rbxassetid://7743872071",
    ["square"] = "rbxassetid://7743872181",
    ["star-half"] = "rbxassetid://7734068258",
    ["star"] = "rbxassetid://7734068321",
    ["stop-circle"] = "rbxassetid://7734068379",
    ["stretch-horizontal"] = "rbxassetid://8997387754",
    ["stretch-vertical"] = "rbxassetid://8997387862",
    ["strikethrough"] = "rbxassetid://7734068425",
    ["subscript"] = "rbxassetid://8997387937",
    ["sun"] = "rbxassetid://7734068495",
    ["sunrise"] = "rbxassetid://7743872365",
    ["sunset"] = "rbxassetid://7734070982",
    ["superscript"] = "rbxassetid://8997388036",
    ["swiss-franc"] = "rbxassetid://7734071038",
    ["switch-camera"] = "rbxassetid://7743872492",
    ["table"] = "rbxassetid://7734073253",
    ["tablet"] = "rbxassetid://7743872620",
    ["tag"] = "rbxassetid://7734075797",
    ["target"] = "rbxassetid://7743872758",
    ["tent"] = "rbxassetid://7734078943",
    ["terminal-square"] = "rbxassetid://7734079055",
    ["terminal"] = "rbxassetid://7743872929",
    ["text-cursor-input"] = "rbxassetid://8997388094",
    ["text-cursor"] = "rbxassetid://8997388195",
    ["thermometer-snowflake"] = "rbxassetid://7743873074",
    ["thermometer-sun"] = "rbxassetid://7734084018",
    ["thermometer"] = "rbxassetid://7734084149",
    ["thumbs-down"] = "rbxassetid://7734084236",
    ["thumbs-up"] = "rbxassetid://7743873212",
    ["ticket"] = "rbxassetid://7734086558",
    ["timer-off"] = "rbxassetid://8997388325",
    ["timer-reset"] = "rbxassetid://7743873336",
    ["timer"] = "rbxassetid://7743873443",
    ["toggle-left"] = "rbxassetid://7734091286",
    ["toggle-right"] = "rbxassetid://7743873539",
    ["tornado"] = "rbxassetid://7743873633",
    ["trash-2"] = "rbxassetid://7743873772",
    ["trash"] = "rbxassetid://7743873871",
    ["trello"] = "rbxassetid://7743873996",
    ["trending-down"] = "rbxassetid://7743874143",
    ["trending-up"] = "rbxassetid://7743874262",
    ["triangle"] = "rbxassetid://7743874367",
    ["truck"] = "rbxassetid://7743874482",
    ["tv-2"] = "rbxassetid://7743874599",
    ["tv"] = "rbxassetid://7743874674",
    ["type"] = "rbxassetid://7743874740",
    ["umbrella"] = "rbxassetid://7743874820",
    ["underline"] = "rbxassetid://7743874904",
    ["undo"] = "rbxassetid://7743874974",
    ["unlink-2"] = "rbxassetid://7743875069",
    ["unlink"] = "rbxassetid://7743875149",
    ["unlock"] = "rbxassetid://7743875263",
    ["upload-cloud"] = "rbxassetid://7743875358",
    ["upload"] = "rbxassetid://7743875428",
    ["user-check"] = "rbxassetid://7743875503",
    ["user-minus"] = "rbxassetid://7743875629",
    ["user-plus"] = "rbxassetid://7743875759",
    ["user-x"] = "rbxassetid://7743875879",
    ["user"] = "rbxassetid://7743875962",
    ["users"] = "rbxassetid://7743876054",
    ["verified"] = "rbxassetid://7743876142",
    ["vibrate"] = "rbxassetid://7743876302",
    ["video-off"] = "rbxassetid://7743876466",
    ["video"] = "rbxassetid://7743876610",
    ["view"] = "rbxassetid://7743876754",
    ["voicemail"] = "rbxassetid://7743876916",
    ["volume-1"] = "rbxassetid://7743877081",
    ["volume-2"] = "rbxassetid://7743877250",
    ["volume-x"] = "rbxassetid://7743877381",
    ["volume"] = "rbxassetid://7743877487",
    ["wallet"] = "rbxassetid://7743877573",
    ["wand"] = "rbxassetid://8997388430",
    ["watch"] = "rbxassetid://7743877668",
    ["webcam"] = "rbxassetid://7743877896",
    ["wifi-off"] = "rbxassetid://7743878056",
    ["wifi"] = "rbxassetid://7743878148",
    ["wind"] = "rbxassetid://7743878264",
    ["wrap-text"] = "rbxassetid://8997388548",
    ["wrench"] = "rbxassetid://7743878358",
    ["x-circle"] = "rbxassetid://7743878496",
    ["x-octagon"] = "rbxassetid://7743878618",
    ["x-square"] = "rbxassetid://7743878737",
    ["x"] = "rbxassetid://7743878857",
    ["zoom-in"] = "rbxassetid://7743878977",
    ["zoom-out"] = "rbxassetid://7743879082",
    ["sword"] = "rbxassetid://7733674079",
}

end)()

-- ============================================================
--  Helpers
-- ============================================================
local function rgb(r, g, b)
    return Color3.fromRGB(r, g, b)
end

local FONT_PATH = "rbxasset://fonts/families/BuilderSans.json"
local FONT_BASE = env.NullUIFontBase or "https://raw.githubusercontent.com/NullPlayers/Null-Project/main/"
local FONT_FILES = {Regular = "NullSans-Regular.ttf", Medium = "NullSans-Medium.ttf"}
local FONT_DIR = "NullUI"

-- downloads the TTF once, builds a font family json around it and returns the family asset (or nil)
local function loadCustomFont()
    if env.NullUICustomFont == false then
        return nil
    end
    local getAsset = getcustomasset or getsynasset
    if not (writefile and isfile and readfile and getAsset) then
        return nil
    end
    local ok, family = pcall(function()
        if makefolder and isfolder and not isfolder(FONT_DIR) then
            makefolder(FONT_DIR)
        end
        local function validTtf(data)
            -- real TTF starts with 00 01 00 00 ("true" / "OTTO" are fine too); a GitHub html page is not
            local head = type(data) == "string" and data:sub(1, 4) or ""
            return #head == 4 and (head == "\0\1\0\0" or head == "true" or head == "OTTO")
        end
        -- downloads one TTF into the workspace once (cached), returns its asset id
        local function fetchFont(fileName)
            local path = FONT_DIR .. "/" .. fileName
            local data = isfile(path) and readfile(path) or nil
            if not validTtf(data) then
                local url = FONT_BASE .. fileName
                local okGet, body = pcall(function()
                    return game:HttpGet(url)
                end)
                if not okGet then
                    local req = (request or http_request or (syn and syn.request) or (http and http.request))
                    local res = req and req({Url = url, Method = "GET"})
                    body = res and res.Body
                end
                assert(validTtf(body), "font download failed: " .. fileName)
                writefile(path, body)
            end
            return getAsset(path)
        end
        local regularAsset = fetchFont(FONT_FILES.Regular)
        local okMedium, mediumAsset = pcall(fetchFont, FONT_FILES.Medium)
        if not okMedium then
            mediumAsset = regularAsset -- no Medium file: fall back to Regular for the heavier weights
        end
        local jsonPath = FONT_DIR .. "/NullSans.json"
        local faces = {}
        for _, face in ipairs({{"Regular", 400, regularAsset}, {"Medium", 500, mediumAsset},
            {"SemiBold", 600, mediumAsset}, {"Bold", 700, mediumAsset}}) do
            faces[#faces + 1] = {name = face[1], weight = face[2], style = "normal", assetId = face[3]}
        end
        writefile(jsonPath, HttpService:JSONEncode({name = "NullSans", faces = faces}))
        return getAsset(jsonPath)
    end)
    if ok and family then
        return family
    end
    return nil
end

local customFamily = loadCustomFont()
local FONT, FONT_MEDIUM
if customFamily then
    local okFont = pcall(function()
        FONT = Font.new(customFamily)
        FONT_MEDIUM = Font.new(customFamily, Enum.FontWeight.Medium)
    end)
    if not okFont then
        FONT, FONT_MEDIUM = nil, nil
    end
end
FONT = FONT or Font.new(FONT_PATH)
FONT_MEDIUM = FONT_MEDIUM or Font.new(FONT_PATH, Enum.FontWeight.Medium)
local CUSTOM_FONT_OK = customFamily ~= nil and FONT ~= nil
-- NullSans has no accents (Spanish / Vietnamese), so those languages switch to BuilderSans
local FONT_FALLBACK = Font.new(FONT_PATH)
local FONT_FALLBACK_MEDIUM = Font.new(FONT_PATH, Enum.FontWeight.Medium)

-- ============================================================
--  Language / translation core
-- ============================================================
--[[I18N-BEGIN]]
local LANGS = {
    {code = "id", flag = "id"},
    {code = "en", flag = "en"},
    {code = "es", flag = "es"},
    {code = "vi", flag = "vi"},
}

-- language names, written in every UI language: LANG_NAMES[ui language][language]
local LANG_NAMES = {
    id = {id = "Indonesia", en = "Inggris", es = "Spanyol", vi = "Vietnam"},
    en = {id = "Indonesian", en = "English", es = "Spanish", vi = "Vietnamese"},
    es = {id = "Indonesio", en = "Inglés", es = "Español", vi = "Vietnamita"},
    vi = {id = "Tiếng Indonesia", en = "Tiếng Anh", es = "Tiếng Tây Ban Nha", vi = "Tiếng Việt"},
}

local I18N = {
    Lang = "en",
    Auto = true,        -- translate unknown text online (Google) and cache it
    Index = {},         -- normalized text -> {id=, en=, es=, vi=}
    Cache = {},         -- Cache[lang][source text] = translation (online results, saved to disk)
    Pending = {},
    Failed = {},
    Queue = {},
    Workers = 0,
    SaveQueued = false,
    NoHttp = false,
}

local LANG_FILE = FONT_DIR .. "/language.txt"
local CACHE_FILE = FONT_DIR .. "/translations.json"

local function validLang(code)
    for _, lang in ipairs(LANGS) do
        if lang.code == code then
            return true
        end
    end
    return false
end

local function normKey(text)
    return (text:lower():gsub("^%s+", ""):gsub("%s+$", ""))
end

local function ensureFolder()
    pcall(function()
        if makefolder and isfolder and not isfolder(FONT_DIR) then
            makefolder(FONT_DIR)
        end
    end)
end

-- entries: { ["source text"] = {id = "...", en = "...", es = "...", vi = "..."} }
local function addEntries(entries)
    for source, entry in pairs(entries) do
        if type(source) == "string" and type(entry) == "table" then
            I18N.Index[normKey(source)] = entry
            for _, lang in ipairs(LANGS) do
                local variant = entry[lang.code]
                if type(variant) == "string" then
                    local key = normKey(variant)
                    I18N.Index[key] = I18N.Index[key] or entry
                end
            end
        end
    end
end

do
    local list = {
        {"About", "Tentang", "Acerca de", "Giới thiệu"},
        {"Can you join?", "Mau gabung?", "¿Quieres unirte?", "Bạn có muốn tham gia không?"},
        {"By Coops, Website: https://coop-website.wasmer.app", "Oleh Coops, Website: https://coop-website.wasmer.app",
            "Por Coops, sitio web: https://coop-website.wasmer.app", "Bởi Coops, Website: https://coop-website.wasmer.app"},
        {"Copy Website Link", "Salin Link Website", "Copiar enlace del sitio web", "Sao chép liên kết website"},
        {"Copy", "Salin", "Copiar", "Sao chép"},
        {"Copied!", "Tersalin!", "¡Copiado!", "Đã sao chép!"},
        {"Website link has been copied!", "Link website sudah disalin!", "¡El enlace del sitio web se ha copiado!", "Đã sao chép liên kết website!"},
        {"Failed", "Gagal", "Falló", "Thất bại"},
        {"Your executor doesn't support setclipboard", "Executor lu nggak support setclipboard",
            "Tu executor no es compatible con setclipboard", "Executor của bạn không hỗ trợ setclipboard"},
        {"Notify by Null", "Notifikasi dari Null", "Notificación de Null", "Thông báo từ Null"},
        {"NullUI Created by Coops Team", "NullUI dibuat oleh Tim Coops", "NullUI creado por el equipo de Coops", "NullUI được tạo bởi nhóm Coops"},
        {"Run", "Jalankan", "Ejecutar", "Chạy"},
        {"None", "Tidak ada", "Ninguno", "Không có"},
        {"Search...", "Cari...", "Buscar...", "Tìm kiếm..."},
        {"Type here...", "Ketik di sini...", "Escribe aquí...", "Nhập tại đây..."},
        {"Select...", "Pilih...", "Seleccionar...", "Chọn..."},
        {"Main", "Utama", "Principal", "Chính"},
        {"Home", "Beranda", "Inicio", "Trang chủ"},
        {"Settings", "Pengaturan", "Ajustes", "Cài đặt"},
        {"Language", "Bahasa", "Idioma", "Ngôn ngữ"},
        {"Close", "Tutup", "Cerrar", "Đóng"},
        {"Minimize", "Perkecil", "Minimizar", "Thu nhỏ"},
        {"Open", "Buka", "Abrir", "Mở"},
        {"Enabled", "Aktif", "Activado", "Đã bật"},
        {"Disabled", "Nonaktif", "Desactivado", "Đã tắt"},
        {"Enable", "Aktifkan", "Activar", "Bật"},
        {"Disable", "Nonaktifkan", "Desactivar", "Tắt"},
        {"On", "Nyala", "Activado", "Bật"},
        {"Off", "Mati", "Desactivado", "Tắt"},
        {"Speed", "Kecepatan", "Velocidad", "Tốc độ"},
        {"Walk Speed", "Kecepatan Jalan", "Velocidad al caminar", "Tốc độ đi bộ"},
        {"Jump", "Lompat", "Saltar", "Nhảy"},
        {"Jump Power", "Kekuatan Lompat", "Fuerza de salto", "Sức nhảy"},
        {"Fly", "Terbang", "Volar", "Bay"},
        {"Player", "Pemain", "Jugador", "Người chơi"},
        {"Players", "Pemain", "Jugadores", "Người chơi"},
        {"Visuals", "Visual", "Visuales", "Hình ảnh"},
        {"Combat", "Pertarungan", "Combate", "Chiến đấu"},
        {"Teleport", "Teleportasi", "Teletransporte", "Dịch chuyển"},
        {"Misc", "Lainnya", "Varios", "Khác"},
        {"Credits", "Kredit", "Créditos", "Ghi công"},
        {"Theme", "Tema", "Tema", "Giao diện"},
        {"Color", "Warna", "Color", "Màu sắc"},
        {"Volume", "Volume", "Volumen", "Âm lượng"},
        {"Loop", "Ulangi", "Repetir", "Lặp lại"},
        {"Play", "Putar", "Reproducir", "Phát"},
        {"Pause", "Jeda", "Pausa", "Tạm dừng"},
        {"Playing", "Memutar", "Reproduciendo", "Đang phát"},
        {"Ended", "Selesai", "Finalizado", "Đã kết thúc"},
        {"Loaded", "Termuat", "Cargado", "Đã tải"},
        {"Loading...", "Memuat...", "Cargando...", "Đang tải..."},
        {"Downloading video...", "Mengunduh video...", "Descargando video...", "Đang tải video..."},
        {"Resolving YouTube...", "Memproses YouTube...", "Resolviendo YouTube...", "Đang xử lý YouTube..."},
        {"Error", "Error", "Error", "Lỗi"},
        {"Success", "Berhasil", "Éxito", "Thành công"},
        {"Warning", "Peringatan", "Advertencia", "Cảnh báo"},
        {"Info", "Info", "Información", "Thông tin"},
        {"Notification", "Notifikasi", "Notificación", "Thông báo"},
        {"Save", "Simpan", "Guardar", "Lưu"},
        {"Reset", "Atur ulang", "Restablecer", "Đặt lại"},
        {"Apply", "Terapkan", "Aplicar", "Áp dụng"},
        {"Cancel", "Batal", "Cancelar", "Hủy"},
        {"Yes", "Ya", "Sí", "Có"},
        {"No", "Tidak", "No", "Không"},
        {"Keybind", "Tombol pintas", "Atajo de teclado", "Phím tắt"},
        {"Toggle", "Sakelar", "Interruptor", "Công tắc"},
        {"Button", "Tombol", "Botón", "Nút"},
        {"Slider", "Penggeser", "Control deslizante", "Thanh trượt"},
        {"Dropdown", "Dropdown", "Menú desplegable", "Danh sách thả xuống"},
        {"Input", "Input", "Entrada", "Ô nhập"},
        {"Label", "Label", "Etiqueta", "Nhãn"},
        {"Section", "Bagian", "Sección", "Phần"},
        {"Element", "Elemen", "Elemento", "Phần tử"},
    }
    local entries = {}
    for _, row in ipairs(list) do
        entries[row[1]] = {en = row[1], id = row[2], es = row[3], vi = row[4]}
    end
    addEntries(entries)
end

-- saved language > Roblox language of the player > English
local function detectLanguage()
    local saved
    pcall(function()
        if isfile and isfile(LANG_FILE) then
            saved = readfile(LANG_FILE):gsub("%s+", "")
        end
    end)
    if saved and validLang(saved) then
        return saved
    end
    for _, property in ipairs({"RobloxLocaleId", "SystemLocaleId"}) do
        local ok, locale = pcall(function()
            return game:GetService("LocalizationService")[property]
        end)
        local code = ok and type(locale) == "string" and locale:lower():match("^(%a+)") or nil
        if code and validLang(code) then
            return code
        end
    end
    return "en"
end

local function loadCache()
    pcall(function()
        if isfile and isfile(CACHE_FILE) then
            local data = HttpService:JSONDecode(readfile(CACHE_FILE))
            if type(data) == "table" then
                for lang, map in pairs(data) do
                    if validLang(lang) and type(map) == "table" then
                        I18N.Cache[lang] = map
                    end
                end
            end
        end
    end)
end

local function queueSave()
    if I18N.SaveQueued or not writefile then
        return
    end
    I18N.SaveQueued = true
    task.delay(2, function()
        I18N.SaveQueued = false
        pcall(function()
            ensureFolder()
            writefile(CACHE_FILE, HttpService:JSONEncode(I18N.Cache))
        end)
    end)
end

local function googleTranslate(text, lang)
    local url = "https://translate.googleapis.com/translate_a/single?client=gtx&sl=auto&tl=" .. lang
        .. "&dt=t&q=" .. HttpService:UrlEncode(text)
    local ok, body = pcall(function()
        return game:HttpGet(url)
    end)
    if not ok then
        local req = request or http_request or (syn and syn.request) or (http and http.request)
        if not req then
            I18N.NoHttp = true
            error("no http function")
        end
        local res = req({Url = url, Method = "GET"})
        body = res and res.Body
    end
    local data = HttpService:JSONDecode(body)
    local out = {}
    for _, segment in ipairs(data[1] or {}) do
        if type(segment[1]) == "string" then
            out[#out + 1] = segment[1]
        end
    end
    return table.concat(out)
end

local function worker()
    while #I18N.Queue > 0 and not I18N.NoHttp do
        local job = table.remove(I18N.Queue, 1)
        local ok, result = pcall(googleTranslate, job.text, job.lang)
        I18N.Pending[job.key] = nil
        if ok and type(result) == "string" and result ~= "" then
            I18N.Cache[job.lang] = I18N.Cache[job.lang] or {}
            I18N.Cache[job.lang][job.text] = result
            queueSave()
            if job.lang == I18N.Lang and I18N.onTranslated then
                I18N.onTranslated()
            end
        else
            I18N.Failed[job.key] = true
        end
    end
    I18N.Workers -= 1
end

local function enqueue(text, lang)
    local key = lang .. "\0" .. text
    if I18N.Pending[key] or I18N.Failed[key] or #text > 400 or I18N.NoHttp then
        return
    end
    I18N.Pending[key] = true
    table.insert(I18N.Queue, {text = text, lang = lang, key = key})
    if I18N.Workers < 3 then
        I18N.Workers += 1
        task.spawn(worker)
    end
end

local function lookup(text, lang)
    local entry = I18N.Index[normKey(text)]
    if entry and type(entry[lang]) == "string" then
        return entry[lang]
    end
    local cache = I18N.Cache[lang]
    return cache and cache[text] or nil
end

-- returns the text in `lang` (default: current language). Unknown text is translated online in the
-- background (if enabled); until the result arrives the original text is returned.
function I18N.translate(text, lang)
    lang = lang or I18N.Lang
    if type(text) ~= "string" or not text:find("%a%a") then
        return text
    end
    local hit = lookup(text, lang)
    if hit then
        return hit
    end
    -- "50 studs" -> keep the number, translate the rest
    local prefix, rest = text:match("^([%d%s%.,%%%-%+:/]+)(.*)$")
    if prefix and rest ~= "" and rest:find("%a") then
        return prefix .. I18N.translate(rest, lang)
    end
    -- "Option A, Option B" (multi select summary) -> translate every item on its own
    if text:find(", ", 1, true) and not text:find("[%.!%?]") then
        local parts = string.split(text, ", ")
        local short = #parts > 1
        for _, part in ipairs(parts) do
            local words = 0
            for _ in part:gmatch("%S+") do
                words += 1
            end
            if words > 4 then
                short = false
            end
        end
        if short then
            for index, part in ipairs(parts) do
                parts[index] = I18N.translate(part, lang)
            end
            return table.concat(parts, ", ")
        end
    end
    if I18N.Auto then
        enqueue(text, lang)
    end
    return text
end

I18N.Lang = detectLanguage()
loadCache()
--[[I18N-END]]


local Library = {
    Version = "1.3.0",
    Flags = {},
    Transparency = 0,
    FontLoaded = false,
    DiacriticFallback = true, -- es / vi use BuilderSans (accents); set false to keep NullSans everywhere
    Windows = {},
    Icons = Icons,
}

Library.Themes = {
    Default = {
        Panel = rgb(24, 24, 24), Field = rgb(17, 17, 17), Border = rgb(44, 44, 44),
        Text = rgb(242, 242, 242), Muted = rgb(174, 174, 174),
        Accent = rgb(230, 230, 230), AccentHover = rgb(250, 250, 250), AccentText = rgb(24, 24, 24),
        Hover = rgb(36, 36, 36),
    },
    Amethyst = {
        Panel = rgb(28, 20, 38), Field = rgb(20, 14, 28), Border = rgb(58, 42, 78),
        Text = rgb(244, 238, 252), Muted = rgb(178, 162, 200),
        Accent = rgb(170, 110, 235), AccentHover = rgb(190, 140, 248), AccentText = rgb(15, 8, 22),
        Hover = rgb(42, 30, 58),
    },
    Galaxy = {
        Panel = rgb(18, 16, 34), Field = rgb(12, 10, 24), Border = rgb(44, 40, 82),
        Text = rgb(238, 238, 255), Muted = rgb(160, 160, 200),
        Accent = rgb(120, 100, 255), AccentHover = rgb(150, 130, 255), AccentText = rgb(10, 8, 24),
        Hover = rgb(30, 28, 58),
    },
    Midnight = {
        Panel = rgb(14, 18, 30), Field = rgb(9, 12, 22), Border = rgb(32, 40, 64),
        Text = rgb(232, 238, 250), Muted = rgb(150, 162, 188),
        Accent = rgb(88, 130, 230), AccentHover = rgb(118, 155, 245), AccentText = rgb(8, 12, 24),
        Hover = rgb(24, 32, 52),
    },
    Violet = {
        Panel = rgb(26, 18, 40), Field = rgb(18, 12, 30), Border = rgb(62, 44, 92),
        Text = rgb(246, 240, 255), Muted = rgb(184, 168, 210),
        Accent = rgb(138, 92, 246), AccentHover = rgb(160, 120, 255), AccentText = rgb(255, 255, 255),
        Hover = rgb(40, 28, 62),
    },
    Blue = {
        Panel = rgb(16, 22, 36), Field = rgb(11, 16, 28), Border = rgb(36, 52, 84),
        Text = rgb(240, 245, 255), Muted = rgb(160, 175, 205),
        Accent = rgb(59, 130, 246), AccentHover = rgb(96, 155, 255), AccentText = rgb(255, 255, 255),
        Hover = rgb(28, 40, 66),
    },
    Ocean = {
        Panel = rgb(12, 28, 34), Field = rgb(8, 20, 26), Border = rgb(28, 64, 76),
        Text = rgb(234, 248, 250), Muted = rgb(150, 184, 192),
        Accent = rgb(34, 190, 200), AccentHover = rgb(70, 214, 224), AccentText = rgb(6, 22, 26),
        Hover = rgb(22, 48, 58),
    },
    Black = {
        Panel = rgb(10, 10, 10), Field = rgb(4, 4, 4), Border = rgb(30, 30, 30),
        Text = rgb(255, 255, 255), Muted = rgb(150, 150, 150),
        Accent = rgb(255, 255, 255), AccentHover = rgb(225, 225, 225), AccentText = rgb(0, 0, 0),
        Hover = rgb(24, 24, 24),
    },
}

local function resolveTheme(theme)
    local base = Library.Themes.Default
    local source = base
    if type(theme) == "table" then
        source = theme
    elseif type(theme) == "string" and Library.Themes[theme] then
        source = Library.Themes[theme]
    end
    local out = {}
    for key, value in pairs(base) do
        out[key] = source[key] or value
    end
    return out
end

-- Ikon gti dipakai duluan; nama yang tidak ada padanannya tetap pakai Lucide
local gtiIcon = (function()
    local ok, gti = pcall(function()
        return loadstring(game:HttpGet("https://raw.githubusercontent.com/NullPlayers/Null-Project/refs/heads/main/gti.lua"))()
    end)
    if not ok then warn("NullUI: gti gagal dimuat: " .. tostring(gti)) end

    local NAMES = {}
    for name in ("addfile arrow autoexecnotify battery bolt clear clipboard clock close cloud console controller delete discord dropdown eraser error errornotify execute exit file filedownload filenclipboard filter home info infonotify key localfile logo open options play save search settings sheildnotify star successnotify sunlarge sunsmall tallarrow telegram textwindow tick timer unverified verified views warning warningred website wifi"):gmatch("%S+") do NAMES[name] = name end
    NAMES.shieldnotify = "sheildnotify"

    local ALIAS = {
        ["alert-circle"] = "warning",
        ["alert-triangle"] = "warning",
        ["alert-octagon"] = "error",
        ["arrow-right"] = "arrow",
        ["battery-full"] = "battery",
        ["battery-medium"] = "battery",
        ["battery-low"] = "battery",
        ["charge"] = "bolt",
        ["electricity"] = "bolt",
        ["check"] = "tick",
        ["check-circle"] = "successnotify",
        ["x"] = "close",
        ["x-circle"] = "delete",
        ["x-octagon"] = "error",
        ["chevron-down"] = "dropdown",
        ["chevron-right"] = "tallarrow",
        ["terminal"] = "console",
        ["terminal-square"] = "console",
        ["gamepad"] = "controller",
        ["gamepad-2"] = "controller",
        ["trash"] = "clear",
        ["trash-2"] = "clear",
        ["eye"] = "views",
        ["log-out"] = "exit",
        ["file-plus"] = "addfile",
        ["download"] = "filedownload",
        ["copy"] = "filenclipboard",
        ["hard-drive"] = "localfile",
        ["link"] = "open",
        ["external-link"] = "open",
        ["menu"] = "options",
        ["more-horizontal"] = "options",
        ["globe"] = "website",
        ["info"] = "infonotify",
        ["shield"] = "sheildnotify",
        ["shield-alert"] = "sheildnotify",
        ["refresh-cw"] = "autoexecnotify",
        ["send"] = "execute",
        ["sun"] = "sunlarge",
        ["play-circle"] = "play",
    }

    return function(icon)
        if not ok then return nil end
        local key = icon:lower()
        key = ALIAS[key] or NAMES[key]
        if not key then return nil end
        local success, id = pcall(function() return gti.icons[key] end)
        if success and id ~= "" then return id end
        return nil
    end
end)()

local function resolveIcon(icon)
    if icon == nil or icon == false or icon == "" then
        return nil
    end
    if type(icon) == "number" then
        return "rbxassetid://" .. icon
    end
    if type(icon) == "string" then
        local found = gtiIcon(icon) or Icons[icon] or Icons[icon:lower()]
        if found then
            return found
        end
        if icon:match("^%d+$") then
            return "rbxassetid://" .. icon
        end
        return icon
    end
    return nil
end

local function create(className, props, children)
    local instance = Instance.new(className)
    local parent = props.Parent
    props.Parent = nil
    for key, value in pairs(props) do
        if key == "NoTr" then
            -- NoTr = true: the language system leaves this text alone (key names, hex codes, ...)
            if value then
                instance:SetAttribute("NoTr", true)
            end
        else
            instance[key] = value
        end
    end
    for _, child in ipairs(children or {}) do
        child.Parent = instance
    end
    instance.Parent = parent
    return instance
end

local function corner(radius)
    return create("UICorner", {CornerRadius = type(radius) == "number" and UDim.new(0, radius) or radius})
end

local FULL = UDim.new(1, 0)

local function pad(left, right, top, bottom)
    return create("UIPadding", {
        PaddingLeft = UDim.new(0, left),
        PaddingRight = UDim.new(0, right or left),
        PaddingTop = UDim.new(0, top or left),
        PaddingBottom = UDim.new(0, bottom or top or left),
    })
end

local function listLayout(padding)
    return create("UIListLayout", {Padding = UDim.new(0, padding or 8), SortOrder = Enum.SortOrder.LayoutOrder})
end

local function fire(callback, ...)
    if type(callback) ~= "function" then
        return
    end
    local ok, err = pcall(callback, ...)
    if not ok then
        warn("[NullUI] Callback error: " .. tostring(err))
    end
end

local function getCallback(opts)
    return opts.Callback or opts.Function or opts.Func or function() end
end

local function norm(opts, key)
    if type(opts) == "string" then
        return {[key or "Name"] = opts}
    end
    return opts or {}
end

local function toHex(color)
    return string.format("#%02X%02X%02X",
        math.floor(color.R * 255 + 0.5),
        math.floor(color.G * 255 + 0.5),
        math.floor(color.B * 255 + 0.5))
end

local activeTweens = setmetatable({}, {__mode = "k"})

-- style / direction are optional (default: Quart Out). Closing animations use an "In" curve
-- so the motion is actually visible instead of finishing in the first few frames.
local function tween(instance, props, duration, channel, style, direction)
    channel = channel or "main"
    local bag = activeTweens[instance]
    if not bag then
        bag = {}
        activeTweens[instance] = bag
    end
    if bag[channel] then
        bag[channel]:Cancel()
    end
    local t = TweenService:Create(instance,
        TweenInfo.new(duration or 0.18, style or Enum.EasingStyle.Quart, direction or Enum.EasingDirection.Out), props)
    bag[channel] = t
    t:Play()
    return t
end

local function apply(instance, props, animated, duration, channel, style, direction)
    if animated then
        return tween(instance, props, duration, channel, style, direction)
    end
    local bag = activeTweens[instance]
    local running = bag and bag[channel or "main"]
    if running then
        running:Cancel()
    end
    for key, value in pairs(props) do
        instance[key] = value
    end
end

local function getGuiParent()
    local ok, result = pcall(function()
        return gethui and gethui()
    end)
    if ok and typeof(result) == "Instance" then
        return result
    end
    return player:WaitForChild("PlayerGui")
end

local function isPress(input)
    return input.UserInputType == Enum.UserInputType.MouseButton1
        or input.UserInputType == Enum.UserInputType.Touch
end

local function isMove(input)
    return input.UserInputType == Enum.UserInputType.MouseMovement
        or input.UserInputType == Enum.UserInputType.Touch
end

local TREE_FADE_PROPS = {
    {"GuiObject", "BackgroundTransparency"},
    {"TextLabel", "TextTransparency"}, {"TextButton", "TextTransparency"}, {"TextBox", "TextTransparency"},
    {"ImageLabel", "ImageTransparency"}, {"ImageButton", "ImageTransparency"},
    {"ScrollingFrame", "ScrollBarImageTransparency"},
    {"UIStroke", "Transparency"},
}

-- returns {Property = currentValue} for every fadeable property of one instance (or nil)
local function readFade(instance)
    local values
    for _, entry in ipairs(TREE_FADE_PROPS) do
        if instance:IsA(entry[1]) then
            values = values or {}
            values[entry[2]] = instance[entry[2]]
        end
    end
    return values
end

local function collectFade(rootInstance)
    local out = {}
    local rootValues = readFade(rootInstance)
    if rootValues then
        out[rootInstance] = rootValues
    end
    for _, descendant in ipairs(rootInstance:GetDescendants()) do
        local values = readFade(descendant)
        if values then
            out[descendant] = values
        end
    end
    return out
end

-- every fadeable property of the cached instances -> fully transparent
local function setHiddenNow(cache)
    for instance, values in pairs(cache) do
        for property in pairs(values) do
            instance[property] = 1
        end
    end
end

local function tweenHidden(cache, duration, style, direction)
    for instance, values in pairs(cache) do
        local hidden = {}
        for property in pairs(values) do
            hidden[property] = 1
        end
        tween(instance, hidden, duration, "fade", style, direction)
    end
end

local function tweenShown(cache, duration, style, direction)
    for instance, values in pairs(cache) do
        tween(instance, values, duration, "fade", style, direction)
    end
end

-- waits (max ~0.5s) until an automatically sized instance has a real height
local function measureHeight(instance)
    local deadline = os.clock() + 0.5
    while instance.AbsoluteSize.Y <= 0 and os.clock() < deadline do
        RunService.Heartbeat:Wait()
    end
    return instance.AbsoluteSize.Y
end

-- ============================================================
--  Classes
-- ============================================================
local WindowClass = {}
WindowClass.__index = WindowClass

local TabClass = {}
TabClass.__index = TabClass

function WindowClass:_connect(signal, callback)
    local connection = signal:Connect(callback)
    table.insert(self.Connections, connection)
    return connection
end

function WindowClass:_bind(instance, property, token)
    instance[property] = self.Theme[token]
    table.insert(self._binds, {instance, property, token})
end

function WindowClass:_refresher(callback)
    table.insert(self._refreshers, callback)
end

local function addStroke(win, parent, token)
    local stroke = create("UIStroke", {
        Thickness = 1,
        LineJoinMode = Enum.LineJoinMode.Round,
        ApplyStrokeMode = Enum.ApplyStrokeMode.Border,
        Parent = parent,
    })
    win:_bind(stroke, "Color", token or "Border")
    return stroke
end

local function bindDrag(win, handle, callbacks)
    local active = false
    win:_connect(handle.InputBegan, function(input)
        if isPress(input) then
            active = true
            callbacks.Start(input.Position)
        end
    end)
    win:_connect(UserInputService.InputChanged, function(input)
        if active and isMove(input) then
            callbacks.Move(input.Position)
        end
    end)
    win:_connect(UserInputService.InputEnded, function(input)
        if active and isPress(input) then
            active = false
            if callbacks.Finish then
                callbacks.Finish()
            end
        end
    end)
end

-- keeps a UDim2 position on screen: at least keepX px stay visible horizontally, the top edge
-- stays inside the screen and at least keepY px stay visible vertically
local function clampPosition(screen, size, anchor, position, keepX, keepY)
    if screen.X <= 0 or screen.Y <= 0 then
        return position
    end
    local px = position.X.Scale * screen.X + position.X.Offset
    local py = position.Y.Scale * screen.Y + position.Y.Offset
    local left = px - anchor.X * size.X
    local top = py - anchor.Y * size.Y
    local minLeft = keepX - size.X
    local maxLeft = math.max(screen.X - keepX, minLeft)
    local maxTop = math.max(screen.Y - keepY, 0)
    left = math.clamp(left, minLeft, maxLeft)
    top = math.clamp(top, 0, maxTop)
    px = left + anchor.X * size.X
    py = top + anchor.Y * size.Y
    return UDim2.new(position.X.Scale, px - position.X.Scale * screen.X,
        position.Y.Scale, py - position.Y.Scale * screen.Y)
end

-- ============================================================
--  Library API
-- ============================================================
-- ============================================================
--  Language UI: flags, text observer, selector
-- ============================================================
local FLAG_W, FLAG_H = 22, 15

-- flags are drawn with frames (emoji flags don't render in Roblox)
local function makeFlag(win, code, parent, position)
    local backgrounds = {
        id = Color3.fromRGB(206, 17, 38),
        en = Color3.fromRGB(1, 33, 105),
        es = Color3.fromRGB(170, 21, 27),
        vi = Color3.fromRGB(218, 37, 29),
    }
    local flag = create("Frame", {
        Name = "Flag_" .. code, BorderSizePixel = 0, ClipsDescendants = true,
        BackgroundColor3 = backgrounds[code] or Color3.new(1, 1, 1),
        Position = position, Size = UDim2.fromOffset(FLAG_W, FLAG_H), Parent = parent,
    })
    local function bar(color, x, y, w, h)
        create("Frame", {
            BorderSizePixel = 0, BackgroundColor3 = color,
            Position = UDim2.fromOffset(x, y), Size = UDim2.fromOffset(w, h), Parent = flag,
        })
    end
    local function diagonal(color, thickness, rotation)
        create("Frame", {
            BorderSizePixel = 0, BackgroundColor3 = color, AnchorPoint = Vector2.new(0.5, 0.5),
            Position = UDim2.fromOffset(FLAG_W / 2, FLAG_H / 2),
            Size = UDim2.fromOffset(FLAG_W + FLAG_H, thickness), Rotation = rotation, Parent = flag,
        })
    end
    local white = Color3.new(1, 1, 1)
    if code == "id" then
        bar(white, 0, FLAG_H / 2, FLAG_W, FLAG_H / 2)
    elseif code == "es" then
        bar(Color3.fromRGB(241, 191, 0), 0, FLAG_H * 0.25, FLAG_W, FLAG_H * 0.5)
    elseif code == "vi" then
        local star = resolveIcon("star")
        create("ImageLabel", {
            BackgroundTransparency = 1, Image = star or "", ImageColor3 = Color3.fromRGB(255, 255, 0),
            AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromScale(0.5, 0.5),
            Size = UDim2.fromOffset(11, 11), Parent = flag,
        })
    elseif code == "en" then
        local angle = math.deg(math.atan2(FLAG_H, FLAG_W))
        local red = Color3.fromRGB(200, 16, 46)
        diagonal(white, 3.2, angle)
        diagonal(white, 3.2, -angle)
        diagonal(red, 1.2, angle)
        diagonal(red, 1.2, -angle)
        bar(white, 0, (FLAG_H - 4.6) / 2, FLAG_W, 4.6)
        bar(white, (FLAG_W - 4.6) / 2, 0, 4.6, FLAG_H)
        bar(red, 0, (FLAG_H - 2.6) / 2, FLAG_W, 2.6)
        bar(red, (FLAG_W - 2.6) / 2, 0, 2.6, FLAG_H)
    end
    addStroke(win, flag, "Border")
    return flag
end

-- uses the fallback font (BuilderSans) for languages whose accents NullSans doesn't have
local function wantFallbackFont()
    return CUSTOM_FONT_OK and Library.DiacriticFallback ~= false and (I18N.Lang == "es" or I18N.Lang == "vi")
end

local function fixFont(instance)
    if not CUSTOM_FONT_OK then
        return
    end
    local ok, face = pcall(function()
        return instance.FontFace
    end)
    if not ok then
        return
    end
    local heavy = face.Weight.Value >= 500
    if wantFallbackFont() then
        if face.Family == FONT.Family then
            instance.FontFace = heavy and FONT_FALLBACK_MEDIUM or FONT_FALLBACK
        end
    elseif face.Family == FONT_FALLBACK.Family then
        instance.FontFace = heavy and FONT_MEDIUM or FONT
    end
end

-- watches every TextLabel / TextButton text and every TextBox placeholder of the window:
-- whatever the library (or your script) writes there is shown in the current language.
-- Instances with the attribute NoTr are skipped.
local function attachI18N(win, gui)
    local registry = setmetatable({}, {__mode = "k"})
    win._i18nRegistry = registry

    local function show(instance, property, entry)
        local shown = I18N.translate(entry.source)
        entry.shown = shown
        if instance[property] ~= shown then
            instance[property] = shown
        end
        fixFont(instance)
    end

    local function track(instance, property)
        local slots = registry[instance]
        if not slots then
            slots = {}
            registry[instance] = slots
        end
        if slots[property] then
            return
        end
        local entry = {source = instance[property]}
        slots[property] = entry
        show(instance, property, entry)
        instance:GetPropertyChangedSignal(property):Connect(function()
            local current = instance[property]
            if current == entry.shown then
                return -- our own change
            end
            entry.source = current
            show(instance, property, entry)
        end)
    end

    local function consider(instance)
        if win.Destroyed or instance:GetAttribute("NoTr") then
            return
        end
        if instance:IsA("TextLabel") or instance:IsA("TextButton") then
            track(instance, "Text")
        elseif instance:IsA("TextBox") then
            track(instance, "PlaceholderText")
        end
    end

    for _, descendant in ipairs(gui:GetDescendants()) do
        consider(descendant)
    end
    gui.DescendantAdded:Connect(function(descendant)
        task.defer(consider, descendant)
    end)

    function win._i18nRefresh()
        for instance, slots in pairs(registry) do
            if instance.Parent then
                for property, entry in pairs(slots) do
                    show(instance, property, entry)
                end
            end
        end
    end
end

local function buildLanguageSelector(win, topbar, body)
    local buttonWidth = 56
    local langButton = create("TextButton", {
        Name = "Language", Text = "", AutoButtonColor = false, BorderSizePixel = 0,
        Position = UDim2.new(1, -(80 + buttonWidth), 0, 20), Size = UDim2.fromOffset(buttonWidth, 24), Parent = topbar,
    }, {corner(6)})
    win:_bind(langButton, "BackgroundColor3", "Panel")

    local buttonFlags = {}
    for _, lang in ipairs(LANGS) do
        local flag = makeFlag(win, lang.flag, langButton, UDim2.fromOffset(7, 4.5))
        flag.Visible = false
        buttonFlags[lang.code] = flag
    end
    local chevron = create("ImageLabel", {
        BackgroundTransparency = 1, Image = resolveIcon("chevron-down") or "",
        Position = UDim2.fromOffset(34, 5), Size = UDim2.fromOffset(14, 14), Parent = langButton,
    })
    win:_bind(chevron, "ImageColor3", "Muted")

    -- popup (child of the body, above everything) + a click catcher behind it ------------
    local popupHeight = #LANGS * 32 + (#LANGS - 1) * 2 + 12
    local catcher = create("TextButton", {
        Name = "LanguageCatcher", Text = "", AutoButtonColor = false, BackgroundTransparency = 1,
        Visible = false, Size = UDim2.fromScale(1, 1), ZIndex = 30, Parent = body,
    })
    local popup = create("Frame", {
        Name = "LanguagePopup", Visible = false, BorderSizePixel = 0,
        AnchorPoint = Vector2.new(1, 0), Position = UDim2.new(1, -18, 0, 52),
        Size = UDim2.fromOffset(210, popupHeight), ZIndex = 31, Parent = body,
    }, {corner(8)})
    win:_bind(popup, "BackgroundColor3", "Field")
    addStroke(win, popup)
    local popupScale = create("UIScale", {Scale = 1, Parent = popup})

    local rows = {}
    for index, lang in ipairs(LANGS) do
        local row = create("TextButton", {
            Name = lang.code, Text = "", AutoButtonColor = false, BorderSizePixel = 0,
            Position = UDim2.fromOffset(6, 6 + (index - 1) * 34), Size = UDim2.new(1, -12, 0, 32), Parent = popup,
        }, {corner(6)})
        makeFlag(win, lang.flag, row, UDim2.fromOffset(10, 8.5))
        local label = create("TextLabel", {
            NoTr = true, BackgroundTransparency = 1, Text = "", FontFace = FONT_MEDIUM, TextSize = 14,
            TextXAlignment = Enum.TextXAlignment.Left, TextTruncate = Enum.TextTruncate.AtEnd,
            Position = UDim2.fromOffset(44, 0), Size = UDim2.new(1, -74, 1, 0), Parent = row,
        })
        win:_bind(label, "TextColor3", "Text")
        local check = create("ImageLabel", {
            BackgroundTransparency = 1, Image = resolveIcon("check") or "", Visible = false,
            AnchorPoint = Vector2.new(1, 0.5), Position = UDim2.new(1, -8, 0.5, 0), Size = UDim2.fromOffset(16, 16), Parent = row,
        })
        win:_bind(check, "ImageColor3", "Text")
        rows[index] = {code = lang.code, row = row, label = label, check = check}
    end

    local open = false
    local function setOpen(state)
        if state == open then
            return
        end
        open = state
        if state then
            popup.Visible = true
            catcher.Visible = true
            popupScale.Scale = 0.94
            tween(popupScale, {Scale = 1}, 0.14, "motion", Enum.EasingStyle.Quart, Enum.EasingDirection.Out)
        else
            catcher.Visible = false
            tween(popupScale, {Scale = 0.94}, 0.1, "motion", Enum.EasingStyle.Quart, Enum.EasingDirection.In)
            task.delay(0.1, function()
                if not open and popup.Parent then
                    popup.Visible = false
                end
            end)
        end
    end
    win._closeLanguage = function()
        setOpen(false)
    end

    local function paintRows()
        local theme = win.Theme
        for _, item in ipairs(rows) do
            local selected = item.code == I18N.Lang
            item.row.BackgroundColor3 = selected and theme.Hover or theme.Field
            item.check.Visible = selected
        end
    end

    -- called on language change and on theme change (win:_refresher)
    local function refresh()
        for code, flag in pairs(buttonFlags) do
            flag.Visible = code == I18N.Lang
        end
        for _, item in ipairs(rows) do
            item.label.Text = LANG_NAMES[I18N.Lang][item.code]
            fixFont(item.label)
        end
        paintRows()
    end
    win:_refresher(refresh)
    refresh()

    win:_connect(langButton.MouseEnter, function()
        tween(langButton, {BackgroundColor3 = win.Theme.Hover}, 0.12, "bg")
    end)
    win:_connect(langButton.MouseLeave, function()
        tween(langButton, {BackgroundColor3 = win.Theme.Panel}, 0.12, "bg")
    end)
    win:_connect(langButton.Activated, function()
        setOpen(not open)
    end)
    win:_connect(catcher.Activated, function()
        setOpen(false)
    end)
    for _, item in ipairs(rows) do
        win:_connect(item.row.MouseEnter, function()
            tween(item.row, {BackgroundColor3 = win.Theme.Hover}, 0.1, "bg")
        end)
        win:_connect(item.row.MouseLeave, function()
            tween(item.row, {BackgroundColor3 = item.code == I18N.Lang and win.Theme.Hover or win.Theme.Field}, 0.1, "bg")
        end)
        win:_connect(item.row.Activated, function()
            setOpen(false)
            Library:SetLanguage(item.code)
        end)
    end
    return langButton
end

local function refreshAllText()
    for _, window in ipairs(Library.Windows) do
        if window._i18nRefresh then
            window._i18nRefresh()
        end
    end
end

local refreshQueued = false
I18N.onTranslated = function()
    if refreshQueued then
        return
    end
    refreshQueued = true
    task.defer(function()
        refreshQueued = false
        refreshAllText()
    end)
end

-- ---- public language API ---------------------------------------------------------------
Library.Languages = LANGS

-- Library:SetLanguage("id" | "en" | "es" | "vi"[, persist])  (the choice is remembered unless persist == false)
function Library:SetLanguage(code, persist)
    code = type(code) == "string" and code:lower() or ""
    if not validLang(code) then
        return false
    end
    local changed = code ~= I18N.Lang
    I18N.Lang = code
    if persist ~= false then
        pcall(function()
            if writefile then
                ensureFolder()
                writefile(LANG_FILE, code)
            end
        end)
    end
    for _, window in ipairs(Library.Windows) do
        if window._applyLanguage then
            window._applyLanguage()
        end
    end
    if changed and type(Library.OnLanguageChanged) == "function" then
        task.spawn(Library.OnLanguageChanged, code)
    end
    return true
end

function Library:GetLanguage()
    return I18N.Lang
end

-- Library:Translate("Speed") -> text in the current language (or in `lang`)
function Library:Translate(text, lang)
    return I18N.translate(text, lang)
end

-- Library:AddTranslations({["Speed"] = {id = "Kecepatan", en = "Speed", es = "Velocidad", vi = "Tốc độ"}})
function Library:AddTranslations(entries)
    addEntries(entries)
    refreshAllText()
end

-- turn the online translation of unknown text on / off (the built-in dictionary + your own always work)
function Library:SetAutoTranslate(enabled)
    I18N.Auto = enabled ~= false
    if I18N.Auto then
        refreshAllText()
    end
end

function Library:AddTheme(name, theme)
    Library.Themes[name] = theme
end

-- transparency of the window panel: 0 = solid, 0.9 = almost glass
function Library:SetTransparency(value)
    value = math.clamp(tonumber(value) or 0, 0, 0.9)
    Library.Transparency = value
    for _, window in ipairs(Library.Windows) do
        window:SetTransparency(value)
    end
    return value
end

-- Library:GetTransparency() -> current value;  Library:GetTransparency(0.1) -> sets it (and returns it)
function Library:GetTransparency(value)
    if value ~= nil then
        return Library:SetTransparency(value)
    end
    return Library.Transparency
end

function Library:Destroy()
    for _, window in ipairs({table.unpack(Library.Windows)}) do
        window:Destroy()
    end
    table.clear(Library.Windows)
end

function Library:Notify(opts)
    local window = Library.Windows[1]
    if window then
        return window:Notify(opts)
    end
end

-- ============================================================
--  Window
-- ============================================================
local OPEN_TIME = 0.4
local CLOSE_TIME = 0.28
local SLIDE = 14        -- px the window travels while appearing / disappearing
local TOAST_SLIDE = 310 -- px the toasts travel from/to the right edge

function Library:CreateWindow(opts)
    opts = norm(opts)
    if opts.Language then
        Library:SetLanguage(opts.Language, false)
    end
    local win = setmetatable({}, WindowClass)
    win.Name = opts.Name or opts.Title or "NullUI"
    win.Tabs = {}
    win.Connections = {}
    win._binds = {}
    win._refreshers = {}
    win._toastOrder = 0
    win._token = 0
    win._showing = false
    win.Visible = true
    win.Destroyed = false
    win.Closing = false
    win.Flags = Library.Flags
    win._alpha = math.clamp(tonumber(opts.Transparency) or Library.Transparency or 0, 0, 0.9)
    win.ThemeName = type(opts.Theme) == "string" and opts.Theme or "Default"
    win.Theme = resolveTheme(opts.Theme or "Default")

    local sidebarWidth = opts.SidebarWidth or 160
    local topbarHeight = 64
    local guiParent = getGuiParent()

    for _, parent in ipairs({guiParent, player:WaitForChild("PlayerGui")}) do
        local old = parent:FindFirstChild("NullUI")
        if old then
            old:Destroy()
        end
    end

    local gui = create("ScreenGui", {
        Name = "NullUI",
        ResetOnSpawn = false,
        IgnoreGuiInset = true,
        DisplayOrder = 1500,
        ZIndexBehavior = Enum.ZIndexBehavior.Sibling,
        Parent = guiParent,
    })
    win.Gui = gui
    attachI18N(win, gui)

    -- Same structure as the template: root > shadow + card (4px inset) -------------
    local home = UDim2.fromScale(0.5, 0.5)
    local root = create("Frame", {
        Name = "Window",
        AnchorPoint = Vector2.new(0.5, 0.5),
        Position = home + UDim2.fromOffset(0, SLIDE),
        Size = opts.Size or UDim2.fromScale(0.8, 0.9),
        BackgroundTransparency = 1,
        Visible = false,
        ZIndex = 2,
        Parent = gui,
    })
    -- scales around the window center (AnchorPoint 0.5/0.5) for the open / close pop
    local rootScale = create("UIScale", {Scale = 1, Parent = root})
    local shadow = create("Frame", {
        Name = "Shadow", BackgroundColor3 = Color3.new(), BackgroundTransparency = 1, BorderSizePixel = 0,
        Position = UDim2.fromOffset(4, 7), Size = UDim2.new(1, -8, 1, -8), ZIndex = 2, Parent = root,
    }, {corner(12)})
    local card = create("Frame", {
        Name = "Card", BorderSizePixel = 0, BackgroundTransparency = 1,
        Position = UDim2.fromOffset(4, 4), Size = UDim2.new(1, -8, 1, -8), ZIndex = 3, Parent = root,
    }, {corner(12)})
    win:_bind(card, "BackgroundColor3", "Panel")
    local cardStroke = addStroke(win, card)
    cardStroke.Transparency = 1
    -- plain Frame (CanvasGroup made the text blurry), fade is done per element instead
    local body = create("Frame", {
        Name = "Body", BackgroundTransparency = 1, BorderSizePixel = 0,
        Size = UDim2.fromScale(1, 1), ZIndex = 4, Parent = card,
    })
    win.Main = card
    win._shadow = shadow

    local contentCache = {}

    -- keepCache: a show animation is still running, so the current values are half-faded.
    -- Reuse the values remembered earlier instead of remembering the half-faded ones.
    local function fadeContent(hidden, duration, instant, style, direction, keepCache)
        if hidden then
            local previous = keepCache and contentCache or {}
            local fresh = {}
            for _, descendant in ipairs(body:GetDescendants()) do
                local values = previous[descendant] or readFade(descendant)
                if values then
                    fresh[descendant] = values
                    local target = {}
                    for property in pairs(values) do
                        target[property] = 1
                    end
                    apply(descendant, target, not instant, duration, "fade", style, direction)
                end
            end
            contentCache = fresh
        else
            -- elements created while the window was minimized aren't in the cache yet: remember their
            -- real values and start them transparent so they fade in together with everything else
            for _, descendant in ipairs(body:GetDescendants()) do
                if not contentCache[descendant] then
                    local values = readFade(descendant)
                    if values then
                        contentCache[descendant] = values
                        for property in pairs(values) do
                            descendant[property] = 1
                        end
                    end
                end
            end
            for descendant, values in pairs(contentCache) do
                if descendant.Parent then
                    tween(descendant, values, duration, "fade", style, direction)
                end
            end
        end
    end

    local function fade(hidden, duration, instant, style, direction, keepCache)
        apply(card, {BackgroundTransparency = hidden and 1 or win._alpha}, not instant, duration, "fade", style, direction)
        apply(cardStroke, {Transparency = hidden and 1 or 0}, not instant, duration, "fade", style, direction)
        apply(shadow, {BackgroundTransparency = hidden and 1 or (0.65 + win._alpha * 0.35)}, not instant, duration, "fade", style, direction)
        fadeContent(hidden, duration, instant, style, direction, keepCache)
    end

    -- Topbar -------------------------------------------------------------------------
    local topbar = create("Frame", {
        Name = "Topbar", BackgroundTransparency = 1,
        Size = UDim2.new(1, 0, 0, topbarHeight), Parent = body,
    })
    local titleX = 24
    local windowIcon = resolveIcon(opts.Icon)
    if windowIcon then
        local img = create("ImageLabel", {
            BackgroundTransparency = 1, Image = windowIcon,
            Position = UDim2.fromOffset(24, 22), Size = UDim2.fromOffset(20, 20), Parent = topbar,
        })
        win:_bind(img, "ImageColor3", "Text")
        titleX = 54
    end
    local titleLabel = create("TextLabel", {
        Name = "Title", NoTr = not opts.TranslateTitle, BackgroundTransparency = 1, Text = win.Name,
        FontFace = FONT_MEDIUM, TextSize = 20, TextXAlignment = Enum.TextXAlignment.Left,
        TextTruncate = Enum.TextTruncate.AtEnd,
        Position = UDim2.fromOffset(titleX, 20), Size = UDim2.new(1, -(titleX + 90 + (opts.LanguageSelector == false and 0 or 64)), 0, 24), Parent = topbar,
    })
    win:_bind(titleLabel, "TextColor3", "Text")
    win.TitleLabel = titleLabel

    -- Close / minimize buttons: same as the template (24x24, corner 6, 12x1 lines)
    local function controlButton(kind, xOffset)
        local button = create("TextButton", {
            Text = "", AutoButtonColor = false, BorderSizePixel = 0,
            Position = UDim2.new(1, xOffset, 0, 20), Size = UDim2.fromOffset(24, 24), Parent = topbar,
        }, {corner(6)})
        win:_bind(button, "BackgroundColor3", "Panel")
        local lines = {}
        for _, rotation in ipairs(kind == "close" and {45, -45} or {0}) do
            local line = create("Frame", {
                AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromScale(0.5, 0.5),
                Size = UDim2.fromOffset(12, 1), BorderSizePixel = 0, Rotation = rotation,
                ZIndex = 2, Parent = button,
            })
            win:_bind(line, "BackgroundColor3", "Muted")
            table.insert(lines, line)
        end
        win:_connect(button.MouseEnter, function()
            tween(button, {BackgroundColor3 = win.Theme.Hover}, 0.12, "bg")
            for _, line in ipairs(lines) do
                tween(line, {BackgroundColor3 = win.Theme.Text}, 0.12, "bg")
            end
        end)
        win:_connect(button.MouseLeave, function()
            tween(button, {BackgroundColor3 = win.Theme.Panel}, 0.12, "bg")
            for _, line in ipairs(lines) do
                tween(line, {BackgroundColor3 = win.Theme.Muted}, 0.12, "bg")
            end
        end)
        return button
    end
    local closeButton = controlButton("close", -42)
    local minimizeButton = controlButton("minimize", -72)
    if opts.LanguageSelector ~= false then
        buildLanguageSelector(win, topbar, body)
    end
    function win._applyLanguage()
        if win.Destroyed then
            return
        end
        win._i18nRefresh()
        for _, refresh in ipairs(win._refreshers) do
            pcall(refresh)
        end
    end

    local topDivider = create("Frame", {
        BorderSizePixel = 0, Position = UDim2.fromOffset(0, topbarHeight),
        Size = UDim2.new(1, 0, 0, 1), Parent = body,
    })
    win:_bind(topDivider, "BackgroundColor3", "Border")

    -- Sidebar / content --------------------------------------------------------------
    local sideDivider = create("Frame", {
        BorderSizePixel = 0, Position = UDim2.fromOffset(sidebarWidth, topbarHeight + 1),
        Size = UDim2.new(0, 1, 1, -(topbarHeight + 1)), Parent = body,
    })
    win:_bind(sideDivider, "BackgroundColor3", "Border")

    local tabList = create("ScrollingFrame", {
        Name = "Tabs", BackgroundTransparency = 1, BorderSizePixel = 0, ScrollBarThickness = 0,
        Position = UDim2.fromOffset(0, topbarHeight + 1), Size = UDim2.new(0, sidebarWidth, 1, -(topbarHeight + 1)),
        CanvasSize = UDim2.new(), AutomaticCanvasSize = Enum.AutomaticSize.Y,
        ScrollingDirection = Enum.ScrollingDirection.Y, Parent = body,
    }, {listLayout(4), pad(12)})
    win._tabList = tabList

    local content = create("Frame", {
        Name = "Content", BackgroundTransparency = 1, ClipsDescendants = true,
        Position = UDim2.fromOffset(sidebarWidth + 1, topbarHeight + 1),
        Size = UDim2.new(1, -(sidebarWidth + 1), 1, -(topbarHeight + 1)), Parent = body,
    })
    win._content = content

    -- Toasts -------------------------------------------------------------------------
    win._toasts = create("Frame", {
        Name = "Toasts", BackgroundTransparency = 1, AnchorPoint = Vector2.new(1, 1),
        Position = UDim2.new(1, -16, 1, -16), Size = UDim2.new(0, 290, 1, -32), ZIndex = 10, Parent = gui,
    }, {create("UIListLayout", {
        Padding = UDim.new(0, 8), SortOrder = Enum.SortOrder.LayoutOrder,
        VerticalAlignment = Enum.VerticalAlignment.Bottom,
        HorizontalAlignment = Enum.HorizontalAlignment.Right,
    })})

    -- Floating open button (shown while minimized) -----------------------------------
    local floatButton = create("TextButton", {
        Name = "Open", Text = "", AutoButtonColor = false, BorderSizePixel = 0, Visible = false,
        Position = UDim2.fromOffset(20, 70), Size = UDim2.fromOffset(46, 46), ZIndex = 5, Parent = gui,
    }, {corner(12)})
    win:_bind(floatButton, "BackgroundColor3", "Panel")
    addStroke(win, floatButton)
    local floatImg = create("ImageLabel", {
        BackgroundTransparency = 1, Image = windowIcon or resolveIcon("menu") or "",
        AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromScale(0.5, 0.5),
        Size = UDim2.fromOffset(22, 22), Parent = floatButton,
    })
    win:_bind(floatImg, "ImageColor3", "Text")
    local floatScale = create("UIScale", {Scale = 1, Parent = floatButton})
    local floatCache = collectFade(floatButton)

    -- Behaviour ----------------------------------------------------------------------
    local dragMouse, dragFrom
    bindDrag(win, topbar, {
        Start = function(position)
            dragMouse = position
            dragFrom = root.Position
        end,
        Move = function(position)
            local delta = position - dragMouse
            root.Position = clampPosition(gui.AbsoluteSize, root.AbsoluteSize, root.AnchorPoint,
                UDim2.new(dragFrom.X.Scale, dragFrom.X.Offset + delta.X,
                    dragFrom.Y.Scale, dragFrom.Y.Offset + delta.Y), 120, 64)
        end,
        Finish = function()
            win._home = root.Position
        end,
    })

    local floatMoved = false
    local floatMouse, floatFrom
    bindDrag(win, floatButton, {
        Start = function(position)
            floatMoved = false
            floatMouse = position
            floatFrom = floatButton.Position
        end,
        Move = function(position)
            local delta = position - floatMouse
            if delta.Magnitude > 6 then
                floatMoved = true
            end
            floatButton.Position = clampPosition(gui.AbsoluteSize, floatButton.AbsoluteSize,
                floatButton.AnchorPoint,
                UDim2.new(floatFrom.X.Scale, floatFrom.X.Offset + delta.X,
                    floatFrom.Y.Scale, floatFrom.Y.Offset + delta.Y), 46, 46)
        end,
    })

    -- screen size changed (rotation, resize): pull the window / float button back on screen
    win:_connect(gui:GetPropertyChangedSignal("AbsoluteSize"), function()
        if not win._home then
            return
        end
        local screen = gui.AbsoluteSize
        win._home = clampPosition(screen, root.AbsoluteSize, root.AnchorPoint, win._home, 120, 64)
        if win.Visible and not win._showing then
            root.Position = win._home
        end
        floatButton.Position = clampPosition(screen, floatButton.AbsoluteSize, floatButton.AnchorPoint,
            floatButton.Position, 46, 46)
    end)

    win:_connect(minimizeButton.Activated, function()
        win:SetVisible(false)
    end)
    win:_connect(closeButton.Activated, function()
        win:Close()
    end)
    win:_connect(floatButton.Activated, function()
        if not floatMoved then
            win:SetVisible(true)
        end
    end)

    local toggleKey = opts.ToggleKey
    if toggleKey == nil then
        toggleKey = Enum.KeyCode.RightShift
    end
    if toggleKey then
        win:_connect(UserInputService.InputBegan, function(input, processed)
            if not processed and not win._capturing and input.KeyCode == toggleKey then
                win:Toggle()
            end
        end)
    end

    win._root = root
    win._float = floatButton
    win._fade = fade
    win._home = home
    Library.Windows[#Library.Windows + 1] = win

    -- ---- animations ------------------------------------------------------------------
    -- appear: fade-in + scale pop (Back Out) + slide up
    function win._playIn()
        win._token += 1
        local token = win._token
        win._showing = true
        if not root.Visible then
            root.Position = win._home + UDim2.fromOffset(0, SLIDE)
            rootScale.Scale = 0.92
            root.Visible = true
        end
        fade(false, 0.28, false, Enum.EasingStyle.Sine, Enum.EasingDirection.Out)
        tween(rootScale, {Scale = 1}, OPEN_TIME, "motion", Enum.EasingStyle.Back, Enum.EasingDirection.Out)
        tween(root, {Position = win._home}, OPEN_TIME, "motion", Enum.EasingStyle.Quart, Enum.EasingDirection.Out)
        task.delay(OPEN_TIME, function()
            if win._token == token then
                win._showing = false
            end
        end)
    end

    -- disappear: ease-IN curves, so the motion is visible for the whole duration
    function win._playOut(onDone)
        if win._closeLanguage then
            win._closeLanguage()
        end
        win._token += 1
        local token = win._token
        local keepCache = win._showing
        win._showing = false
        fade(true, CLOSE_TIME, false, Enum.EasingStyle.Sine, Enum.EasingDirection.In, keepCache)
        tween(rootScale, {Scale = 0.9}, CLOSE_TIME, "motion", Enum.EasingStyle.Quad, Enum.EasingDirection.In)
        tween(root, {Position = win._home + UDim2.fromOffset(0, SLIDE)}, CLOSE_TIME, "motion",
            Enum.EasingStyle.Quad, Enum.EasingDirection.In)
        task.delay(CLOSE_TIME + 0.02, function()
            if win.Destroyed or win._token ~= token then
                return
            end
            onDone()
        end)
    end

    -- floating open button: pops in / shrinks out
    function win._showFloat()
        floatButton.Visible = true
        setHiddenNow(floatCache)
        floatScale.Scale = 0.6
        tweenShown(floatCache, 0.25, Enum.EasingStyle.Sine, Enum.EasingDirection.Out)
        tween(floatScale, {Scale = 1}, 0.35, "motion", Enum.EasingStyle.Back, Enum.EasingDirection.Out)
    end

    function win._hideFloat()
        if not floatButton.Visible then
            return
        end
        tweenHidden(floatCache, 0.16, Enum.EasingStyle.Quad, Enum.EasingDirection.In)
        tween(floatScale, {Scale = 0.6}, 0.16, "motion", Enum.EasingStyle.Quad, Enum.EasingDirection.In)
        task.delay(0.17, function()
            if win.Visible and not win.Destroyed then
                floatButton.Visible = false
            end
        end)
    end

    -- open animation. Deferred so every element you create right after CreateWindow is part
    -- of the fade-in.
    task.defer(function()
        if win.Destroyed then
            return
        end

        -- built-in credits (turn off with CreateWindow({Credits = false}))
        if opts.Credits ~= false then
            local about = win:CreateTab({Name = "About", Icon = "info"})
            about:CreateCardLabel({
                Title = "Can you join?",
                Content = "By Coops, Website: https://coop-website.wasmer.app",
                Icon = "shield",
            })
            about:CreateButton({
                Name = "Copy Website Link",
                Icon = "link",
                ButtonText = "Copy",
                Callback = function()
                    if setclipboard then
                        setclipboard("https://coop-website.wasmer.app")
                        win:Notify({Title = "Copied!", Content = "Website link has been copied!", Duration = 2})
                    else
                        win:Notify({Title = "Failed", Content = "Executor lu nggak support setclipboard", Duration = 3})
                    end
                end,
            })
            task.delay(0.6, function()
                if not win.Destroyed then
                    win:Notify({Title = "Notify by Null", Content = "NullUI Created by Coops Team", Duration = 3})
                end
            end)
        end

        fade(true, 0, true)
        win._playIn()
    end)
    return win
end

function WindowClass:SetVisible(visible)
    if self.Destroyed or self.Closing or visible == self.Visible then
        return
    end
    self.Visible = visible
    if visible then
        self._hideFloat()
        self._playIn()
    else
        if not self._showing then
            self._home = self._root.Position
        end
        self._playOut(function()
            if self.Visible or self.Destroyed then
                return
            end
            self._root.Visible = false
            self._root.Position = self._home
            self._showFloat()
        end)
    end
end

function WindowClass:Toggle()
    self:SetVisible(not self.Visible)
end

function WindowClass:Close()
    if self.Destroyed or self.Closing then
        return
    end
    self.Closing = true
    if self.Visible then
        self._playOut(function()
            self:Destroy()
        end)
    else
        -- already minimized: just shrink the floating button away, then destroy
        self._hideFloat()
        task.delay(0.2, function()
            self:Destroy()
        end)
    end
end

function WindowClass:SetTransparency(value, animated)
    if self.Destroyed then
        return
    end
    value = math.clamp(tonumber(value) or 0, 0, 0.9)
    self._alpha = value
    -- only touch the panel while it is on screen; a hidden window picks the value up when it fades in
    if self.Visible and not self.Closing and self.Main and self.Main.Parent then
        apply(self.Main, {BackgroundTransparency = value}, animated ~= false, 0.2, "fade")
        if self._shadow then
            apply(self._shadow, {BackgroundTransparency = 0.65 + value * 0.35}, animated ~= false, 0.2, "fade")
        end
    end
    return value
end

function WindowClass:GetTransparency(value)
    if value ~= nil then
        return self:SetTransparency(value)
    end
    return self._alpha
end

function WindowClass:SetTitle(text)
    self.Name = text
    self.TitleLabel.Text = text
end

function WindowClass:SetTheme(theme)
    self.Theme = resolveTheme(theme)
    if type(theme) == "string" then
        self.ThemeName = theme
    end
    for index = #self._binds, 1, -1 do
        local entry = self._binds[index]
        if not entry[1]:IsDescendantOf(self.Gui) then
            table.remove(self._binds, index)
        else
            entry[1][entry[2]] = self.Theme[entry[3]]
        end
    end
    for _, refresh in ipairs(self._refreshers) do
        refresh()
    end
end

function WindowClass:GetTheme()
    return self.ThemeName
end

function WindowClass:Destroy()
    if self.Destroyed then
        return
    end
    self.Destroyed = true
    for _, connection in ipairs(self.Connections) do
        connection:Disconnect()
    end
    table.clear(self.Connections)
    self.Gui:Destroy()
    local index = table.find(Library.Windows, self)
    if index then
        table.remove(Library.Windows, index)
    end
end

-- ============================================================
--  Notify
--  enter: toast slides in from the right + fades in while the older toasts glide up
--  exit : toast slides out + fades out, then its slot collapses so the others glide down
-- ============================================================
function WindowClass:Notify(opts)
    opts = norm(opts, "Content")
    local win = self
    if win.Destroyed then
        return
    end
    local title = opts.Title or opts.Name or self.Name
    local text = opts.Content or opts.Text or opts.Description or ""
    local duration = opts.Duration or 4
    local iconId = resolveIcon(opts.Icon)

    self._toastOrder += 1

    -- holder = the slot in the list layout (its height is animated), toast = the visible card
    local holder = create("Frame", {
        Name = "ToastSlot", BackgroundTransparency = 1, BorderSizePixel = 0,
        Size = UDim2.fromOffset(290, 0),
        LayoutOrder = self._toastOrder, Parent = self._toasts,
    })
    local toast = create("Frame", {
        Name = "Toast", BorderSizePixel = 0,
        Size = UDim2.new(1, 0, 0, 0), AutomaticSize = Enum.AutomaticSize.Y,
        Position = UDim2.fromOffset(TOAST_SLIDE, 0), Parent = holder,
    }, {corner(12)})
    win:_bind(toast, "BackgroundColor3", "Panel")
    addStroke(win, toast)

    local left = 14
    if iconId then
        local img = create("ImageLabel", {
            BackgroundTransparency = 1, Image = iconId,
            Position = UDim2.fromOffset(14, 14), Size = UDim2.fromOffset(18, 18), Parent = toast,
        })
        win:_bind(img, "ImageColor3", "Text")
        left = 44
    end
    local inner = create("Frame", {
        BackgroundTransparency = 1, Size = UDim2.new(1, 0, 0, 0), AutomaticSize = Enum.AutomaticSize.Y, Parent = toast,
    }, {listLayout(3), pad(left, 14, 13, 13)})
    local titleLabel = create("TextLabel", {
        BackgroundTransparency = 1, Text = title, FontFace = FONT_MEDIUM, TextSize = 14,
        TextXAlignment = Enum.TextXAlignment.Left, TextWrapped = true, LayoutOrder = 1,
        Size = UDim2.new(1, 0, 0, 0), AutomaticSize = Enum.AutomaticSize.Y, Parent = inner,
    })
    win:_bind(titleLabel, "TextColor3", "Text")
    if text ~= "" then
        local bodyLabel = create("TextLabel", {
            BackgroundTransparency = 1, Text = text, FontFace = FONT, TextSize = 13,
            TextXAlignment = Enum.TextXAlignment.Left, TextWrapped = true, LayoutOrder = 2,
            Size = UDim2.new(1, 0, 0, 0), AutomaticSize = Enum.AutomaticSize.Y, Parent = inner,
        })
        win:_bind(bodyLabel, "TextColor3", "Muted")
    end

    -- start fully transparent (same frame as creation, so there is no flash)
    local cache = collectFade(toast)
    setHiddenNow(cache)

    local leaving = false
    local function alive()
        return not win.Destroyed and holder.Parent ~= nil
    end

    -- enter
    task.spawn(function()
        local height = measureHeight(toast)
        if not alive() or leaving then
            return
        end
        if height > 0 then
            tween(holder, {Size = UDim2.fromOffset(290, height)}, 0.38, "size",
                Enum.EasingStyle.Quart, Enum.EasingDirection.Out)
        end
        tween(toast, {Position = UDim2.fromOffset(0, 0)}, 0.42, "slide",
            Enum.EasingStyle.Quart, Enum.EasingDirection.Out)
        tweenShown(cache, 0.3, Enum.EasingStyle.Sine, Enum.EasingDirection.Out)
        task.delay(0.4, function()
            if alive() and not leaving then
                holder.AutomaticSize = Enum.AutomaticSize.Y -- from now on follow the content again
            end
        end)
    end)

    -- exit
    local function dismiss()
        if leaving or not alive() then
            return
        end
        leaving = true
        tweenHidden(cache, 0.28, Enum.EasingStyle.Sine, Enum.EasingDirection.In)
        tween(toast, {Position = UDim2.fromOffset(TOAST_SLIDE, 0)}, 0.32, "slide",
            Enum.EasingStyle.Quad, Enum.EasingDirection.In)
        task.delay(0.32, function()
            if not alive() then
                return
            end
            local height = holder.AbsoluteSize.Y
            holder.AutomaticSize = Enum.AutomaticSize.None
            holder.Size = UDim2.fromOffset(290, height)
            tween(holder, {Size = UDim2.fromOffset(290, 0)}, 0.26, "size",
                Enum.EasingStyle.Quart, Enum.EasingDirection.Out)
            task.delay(0.28, function()
                holder:Destroy()
            end)
        end)
    end
    task.delay(duration, dismiss)

    return {Dismiss = dismiss, Instance = toast}
end

-- ============================================================
--  Tabs
-- ============================================================
function WindowClass:SelectTab(tab)
    if self.ActiveTab == tab then
        return
    end
    local previous = self.ActiveTab
    self.ActiveTab = tab
    if previous then
        previous.Page.Visible = false
        previous._render(false)
    end
    tab.Page.Visible = true
    tab._render(true)
end

function WindowClass:CreateTab(opts)
    opts = norm(opts)
    local win = self
    local tab = setmetatable({
        Window = self, Name = opts.Name or opts.Title or "Tab", _order = 0, Elements = {},
    }, TabClass)

    local button = create("TextButton", {
        Name = tab.Name, Text = "", AutoButtonColor = false, BorderSizePixel = 0, BackgroundTransparency = 1,
        Size = UDim2.new(1, 0, 0, 36), LayoutOrder = #self.Tabs + 1, Parent = self._tabList,
    }, {corner(8)})
    local x = 12
    local img
    local iconId = resolveIcon(opts.Icon)
    if iconId then
        img = create("ImageLabel", {
            BackgroundTransparency = 1, Image = iconId,
            Position = UDim2.fromOffset(10, 9), Size = UDim2.fromOffset(18, 18), Parent = button,
        })
        x = 36
    end
    local label = create("TextLabel", {
        BackgroundTransparency = 1, Text = tab.Name, FontFace = FONT_MEDIUM, TextSize = 14,
        TextXAlignment = Enum.TextXAlignment.Left, TextTruncate = Enum.TextTruncate.AtEnd,
        Position = UDim2.fromOffset(x, 0), Size = UDim2.new(1, -(x + 8), 1, 0), Parent = button,
    })

    local page = create("ScrollingFrame", {
        Name = tab.Name, BackgroundTransparency = 1, BorderSizePixel = 0, Visible = false,
        ScrollBarThickness = 3, Size = UDim2.fromScale(1, 1),
        CanvasSize = UDim2.new(), AutomaticCanvasSize = Enum.AutomaticSize.Y,
        ScrollingDirection = Enum.ScrollingDirection.Y, ElasticBehavior = Enum.ElasticBehavior.Never,
        Parent = self._content,
    }, {listLayout(8), pad(24, 24, 20, 20)})
    win:_bind(page, "ScrollBarImageColor3", "Muted")

    tab.Page = page
    tab.Button = button

    local function render(active)
        local theme = win.Theme
        tween(button, {BackgroundTransparency = active and 0 or 1, BackgroundColor3 = theme.Hover}, 0.16, "bg")
        tween(label, {TextColor3 = active and theme.Text or theme.Muted}, 0.16, "color")
        if img then
            tween(img, {ImageColor3 = active and theme.Text or theme.Muted}, 0.16, "color")
        end
    end
    tab._render = render
    button.BackgroundColor3 = win.Theme.Hover
    label.TextColor3 = win.Theme.Muted
    if img then
        img.ImageColor3 = win.Theme.Muted
    end
    win:_refresher(function()
        render(win.ActiveTab == tab)
    end)
    win:_connect(button.Activated, function()
        win:SelectTab(tab)
    end)

    table.insert(self.Tabs, tab)
    if not self.ActiveTab then
        self:SelectTab(tab)
    end
    return tab
end

-- ============================================================
--  Element helpers
-- ============================================================
local function newRow(tab, height, className)
    local win = tab.Window
    tab._order += 1
    local row = create(className or "Frame", {
        BorderSizePixel = 0, Size = UDim2.new(1, 0, 0, height),
        LayoutOrder = tab._order, ClipsDescendants = true, Parent = tab.Page,
    }, {corner(8)})
    if className == "TextButton" then
        row.Text = ""
        row.AutoButtonColor = false
    end
    win:_bind(row, "BackgroundColor3", "Field")
    addStroke(win, row)
    return row
end

local function addTitle(win, parent, opts, reserve, headerHeight)
    headerHeight = headerHeight or 46
    local x = 14
    local iconId = resolveIcon(opts.Icon)
    if iconId then
        local img = create("ImageLabel", {
            BackgroundTransparency = 1, Image = iconId,
            Position = UDim2.fromOffset(14, math.floor((headerHeight - 18) / 2)),
            Size = UDim2.fromOffset(18, 18), Parent = parent,
        })
        win:_bind(img, "ImageColor3", "Muted")
        x = 42
    end
    local label = create("TextLabel", {
        BackgroundTransparency = 1, Text = opts.Name or opts.Title or "Element",
        FontFace = FONT_MEDIUM, TextSize = 14, TextXAlignment = Enum.TextXAlignment.Left,
        TextTruncate = Enum.TextTruncate.AtEnd,
        Position = UDim2.fromOffset(x, 0), Size = UDim2.new(1, -(x + reserve), 0, headerHeight), Parent = parent,
    })
    win:_bind(label, "TextColor3", "Text")
    return label
end

local function hoverRow(win, row)
    win:_connect(row.MouseEnter, function()
        tween(row, {BackgroundColor3 = win.Theme.Hover}, 0.12, "bg")
    end)
    win:_connect(row.MouseLeave, function()
        tween(row, {BackgroundColor3 = win.Theme.Field}, 0.12, "bg")
    end)
end

local function lockScroll(tab, locked)
    tab.Page.ScrollingEnabled = not locked
end

local function attachCommon(object, row, title)
    function object:SetName(text)
        title.Text = text
    end
    function object:SetVisible(visible)
        row.Visible = visible
    end
    function object:Destroy()
        row:Destroy()
    end
    return object
end

-- ============================================================
--  CreateButton
-- ============================================================
function TabClass:CreateButton(opts)
    opts = norm(opts)
    local win = self.Window
    local callback = getCallback(opts)
    local row = newRow(self, 46, "TextButton")
    local title = addTitle(win, row, opts, 110)
    local pill = create("TextLabel", {
        BorderSizePixel = 0, Text = opts.ButtonText or "Run", FontFace = FONT_MEDIUM, TextSize = 14,
        AnchorPoint = Vector2.new(1, 0.5), Position = UDim2.new(1, -6, 0.5, 0),
        Size = UDim2.fromOffset(0, 34), AutomaticSize = Enum.AutomaticSize.X, Parent = row,
    }, {corner(7), pad(16, 16, 0, 0), create("UISizeConstraint", {MinSize = Vector2.new(78, 34)})})
    win:_bind(pill, "BackgroundColor3", "Accent")
    win:_bind(pill, "TextColor3", "AccentText")
    hoverRow(win, row)
    win:_connect(row.MouseEnter, function()
        tween(pill, {BackgroundColor3 = win.Theme.AccentHover}, 0.12, "bg")
    end)
    win:_connect(row.MouseLeave, function()
        tween(pill, {BackgroundColor3 = win.Theme.Accent}, 0.12, "bg")
    end)

    local Button = {Instance = row, Type = "Button"}
    function Button:Fire()
        local theme = win.Theme
        tween(pill, {BackgroundColor3 = theme.Accent:Lerp(Color3.new(0, 0, 0), 0.15)}, 0.08, "bg")
        task.delay(0.12, function()
            if pill.Parent then
                tween(pill, {BackgroundColor3 = win.Theme.Accent}, 0.18, "bg")
            end
        end)
        fire(callback)
    end
    function Button:SetCallback(newCallback)
        callback = newCallback
    end
    function Button:SetButtonText(text)
        pill.Text = text
    end
    win:_connect(row.Activated, function()
        Button:Fire()
    end)
    attachCommon(Button, row, title)
    table.insert(self.Elements, Button)
    return Button
end

-- ============================================================
--  CreateToggle
-- ============================================================
function TabClass:CreateToggle(opts)
    opts = norm(opts)
    local win = self.Window
    local callback = getCallback(opts)
    local row = newRow(self, 46, "TextButton")
    local title = addTitle(win, row, opts, 70)
    local track = create("Frame", {
        BorderSizePixel = 0, AnchorPoint = Vector2.new(1, 0.5), Position = UDim2.new(1, -12, 0.5, 0),
        Size = UDim2.fromOffset(40, 22), Parent = row,
    }, {corner(FULL)})
    local knob = create("Frame", {
        BorderSizePixel = 0, AnchorPoint = Vector2.new(0, 0.5), Position = UDim2.new(0, 3, 0.5, 0),
        Size = UDim2.fromOffset(16, 16), Parent = track,
    }, {corner(FULL)})
    hoverRow(win, row)

    local state = false
    local Toggle = {Instance = row, Type = "Toggle"}

    local function render(animated)
        local theme = win.Theme
        apply(track, {BackgroundColor3 = state and theme.Accent or theme.Border}, animated, 0.16, "color")
        apply(knob, {
            Position = state and UDim2.new(0, 21, 0.5, 0) or UDim2.new(0, 3, 0.5, 0),
            BackgroundColor3 = state and theme.AccentText or theme.Muted,
        }, animated, 0.16, "knob")
    end
    win:_refresher(function()
        render(true)
    end)

    function Toggle:Set(value, silent)
        value = value and true or false
        local changed = value ~= state
        state = value
        render(true)
        if opts.Flag then
            Library.Flags[opts.Flag] = state
        end
        if changed and not silent then
            fire(callback, state)
        end
    end
    function Toggle:Get()
        return state
    end
    function Toggle:Toggle()
        Toggle:Set(not state)
    end
    function Toggle:SetCallback(newCallback)
        callback = newCallback
    end

    state = (opts.Default or opts.Value or opts.CurrentValue) and true or false
    render(false)
    if opts.Flag then
        Library.Flags[opts.Flag] = state
    end
    win:_connect(row.Activated, function()
        Toggle:Toggle()
    end)
    attachCommon(Toggle, row, title)
    table.insert(self.Elements, Toggle)
    return Toggle
end

-- ============================================================
--  CreateSlider
-- ============================================================
function TabClass:CreateSlider(opts)
    opts = norm(opts)
    local win = self.Window
    local tab = self
    local callback = getCallback(opts)
    local min = opts.Min or opts.Minimum or 0
    local max = opts.Max or opts.Maximum or 100
    if max <= min then
        max = min + 1
    end
    local increment = opts.Increment or opts.Step or 1
    local suffix = opts.Suffix or ""

    local row = newRow(self, 66)
    local title = addTitle(win, row, opts, 100, 40)
    local valueLabel = create("TextLabel", {
        BackgroundTransparency = 1, Text = "", FontFace = FONT, TextSize = 13,
        TextXAlignment = Enum.TextXAlignment.Right, AnchorPoint = Vector2.new(1, 0),
        Position = UDim2.new(1, -14, 0, 0), Size = UDim2.fromOffset(90, 40), Parent = row,
    })
    win:_bind(valueLabel, "TextColor3", "Muted")

    local hit = create("TextButton", {
        Text = "", AutoButtonColor = false, BackgroundTransparency = 1,
        Position = UDim2.fromOffset(14, 38), Size = UDim2.new(1, -28, 0, 22), Parent = row,
    })
    local track = create("Frame", {
        BorderSizePixel = 0, AnchorPoint = Vector2.new(0, 0.5), Position = UDim2.new(0, 0, 0.5, 0),
        Size = UDim2.new(1, 0, 0, 6), Parent = hit,
    }, {corner(FULL)})
    win:_bind(track, "BackgroundColor3", "Border")
    local fill = create("Frame", {
        BorderSizePixel = 0, Size = UDim2.new(0, 0, 1, 0), Parent = track,
    }, {corner(FULL)})
    win:_bind(fill, "BackgroundColor3", "Accent")
    local knob = create("Frame", {
        BorderSizePixel = 0, AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.new(0, 0, 0.5, 0),
        Size = UDim2.fromOffset(14, 14), ZIndex = 2, Parent = track,
    }, {corner(FULL)})
    win:_bind(knob, "BackgroundColor3", "AccentHover")

    local value = min
    local Slider = {Instance = row, Type = "Slider"}

    local function round(v)
        v = math.clamp(v, min, max)
        v = math.floor((v - min) / increment + 0.5) * increment + min
        v = math.clamp(v, min, max)
        return tonumber(string.format("%.6f", v))
    end

    function Slider:Set(v, silent, animated)
        v = round(tonumber(v) or min)
        local changed = v ~= value
        value = v
        local alpha = (value - min) / (max - min)
        apply(fill, {Size = UDim2.new(alpha, 0, 1, 0)}, animated, 0.12, "size")
        apply(knob, {Position = UDim2.new(alpha, 0, 0.5, 0)}, animated, 0.12, "size")
        valueLabel.Text = tostring(value) .. suffix
        if opts.Flag then
            Library.Flags[opts.Flag] = value
        end
        if changed and not silent then
            fire(callback, value)
        end
    end
    function Slider:Get()
        return value
    end
    function Slider:SetCallback(newCallback)
        callback = newCallback
    end

    local function fromX(x)
        local alpha = math.clamp((x - track.AbsolutePosition.X) / math.max(track.AbsoluteSize.X, 1), 0, 1)
        Slider:Set(min + (max - min) * alpha, false, false)
    end
    bindDrag(win, hit, {
        Start = function(position)
            lockScroll(tab, true)
            fromX(position.X)
        end,
        Move = function(position)
            fromX(position.X)
        end,
        Finish = function()
            lockScroll(tab, false)
        end,
    })

    Slider:Set(opts.Default or opts.Value or opts.CurrentValue or min, true, false)
    attachCommon(Slider, row, title)
    table.insert(self.Elements, Slider)
    return Slider
end

-- ============================================================
--  CreateDropdown (supports Multi = true)
-- ============================================================
function TabClass:CreateDropdown(opts)
    opts = norm(opts)
    local win = self.Window
    local callback = getCallback(opts)
    local options = {}
    for _, item in ipairs(opts.Options or opts.Values or opts.Items or {}) do
        table.insert(options, tostring(item))
    end
    local multi = (opts.Multi or opts.Multiselect or opts.MultiSelect) and true or false
    local searchable = opts.Searchable
    if searchable == nil then
        searchable = #options > 8
    end
    local OPTION_HEIGHT, GAP = 32, 2
    local maxVisible = opts.MaxVisible or 5
    local searchHeight = searchable and 36 or 0

    local row = newRow(self, 46)
    local header = create("TextButton", {
        Text = "", AutoButtonColor = false, BackgroundTransparency = 1,
        Size = UDim2.new(1, 0, 0, 46), Parent = row,
    })
    local title = addTitle(win, header, opts, 190)
    local summaryLabel = create("TextLabel", {
        BackgroundTransparency = 1, Text = "", FontFace = FONT, TextSize = 13,
        TextXAlignment = Enum.TextXAlignment.Right, TextTruncate = Enum.TextTruncate.AtEnd,
        AnchorPoint = Vector2.new(1, 0), Position = UDim2.new(1, -38, 0, 0),
        Size = UDim2.fromOffset(150, 46), Parent = header,
    })
    win:_bind(summaryLabel, "TextColor3", "Muted")
    local chevron = create("ImageLabel", {
        BackgroundTransparency = 1, Image = resolveIcon("chevron-down") or "",
        AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.new(1, -22, 0, 23),
        Size = UDim2.fromOffset(16, 16), Parent = header,
    })
    win:_bind(chevron, "ImageColor3", "Muted")

    local searchBox
    if searchable then
        searchBox = create("TextBox", {
            Text = "", PlaceholderText = "Search...", ClearTextOnFocus = false, FontFace = FONT, TextSize = 13,
            TextXAlignment = Enum.TextXAlignment.Left, BorderSizePixel = 0,
            Position = UDim2.fromOffset(8, 52), Size = UDim2.new(1, -16, 0, 30), Parent = row,
        }, {corner(6), pad(10, 10, 0, 0)})
        win:_bind(searchBox, "BackgroundColor3", "Panel")
        win:_bind(searchBox, "TextColor3", "Text")
        win:_bind(searchBox, "PlaceholderColor3", "Muted")
    end

    local list = create("ScrollingFrame", {
        BackgroundTransparency = 1, BorderSizePixel = 0, ScrollBarThickness = 2,
        Position = UDim2.fromOffset(8, 52 + searchHeight), Size = UDim2.new(1, -16, 0, 0),
        CanvasSize = UDim2.new(), AutomaticCanvasSize = Enum.AutomaticSize.Y,
        ScrollingDirection = Enum.ScrollingDirection.Y, Parent = row,
    }, {listLayout(GAP)})
    win:_bind(list, "ScrollBarImageColor3", "Muted")

    local selected = {}
    local buttons = {}
    local isOpen = false
    local visibleCount = #options
    local Dropdown = {Instance = row, Type = "Dropdown"}
    local choose, applyFilter

    local function selectedList()
        local out = {}
        for _, option in ipairs(options) do
            if selected[option] then
                table.insert(out, option)
            end
        end
        return out
    end
    local function getValue()
        if multi then
            return selectedList()
        end
        return selectedList()[1]
    end
    local function renderSummary()
        local chosen = selectedList()
        summaryLabel.Text = #chosen == 0 and (opts.Placeholder or "None") or table.concat(chosen, ", ")
    end
    local function renderOptions(animated)
        local theme = win.Theme
        for option, entry in pairs(buttons) do
            local on = selected[option] == true
            apply(entry.Button, {BackgroundTransparency = on and 0 or 1, BackgroundColor3 = theme.Hover}, animated, 0.14, "bg")
            apply(entry.Label, {TextColor3 = on and theme.Text or theme.Muted}, animated, 0.14, "color")
            apply(entry.Check, {ImageTransparency = on and 0 or 1, ImageColor3 = theme.Text}, animated, 0.14, "fade")
        end
    end
    win:_refresher(function()
        renderOptions(true)
    end)

    local function listHeight()
        local n = math.min(visibleCount, maxVisible)
        if n <= 0 then
            return 0
        end
        return n * OPTION_HEIGHT + (n - 1) * GAP
    end
    local function updateSize(animated)
        local h = listHeight()
        list.Size = UDim2.new(1, -16, 0, h)
        apply(row, {Size = UDim2.new(1, 0, 0, isOpen and (52 + searchHeight + h + 8) or 46)}, animated, 0.2, "size")
    end
    local function setOpen(state)
        isOpen = state
        apply(chevron, {Rotation = state and 180 or 0}, true, 0.2, "rot")
        updateSize(true)
    end
    local function fireChange()
        local v = getValue()
        if opts.Flag then
            Library.Flags[opts.Flag] = v
        end
        fire(callback, v)
    end

    function choose(option)
        if multi then
            selected[option] = (not selected[option]) or nil
        else
            selected = {[option] = true}
        end
        renderOptions(true)
        renderSummary()
        fireChange()
        if not multi then
            setOpen(false)
        end
    end

    function applyFilter(animated)
        local query = searchBox and searchBox.Text:lower() or ""
        local count = 0
        for _, option in ipairs(options) do
            local entry = buttons[option]
            if entry then
                local show = query == "" or option:lower():find(query, 1, true) ~= nil
                    or tostring(I18N.translate(option)):lower():find(query, 1, true) ~= nil
                entry.Button.Visible = show
                if show then
                    count += 1
                end
            end
        end
        visibleCount = count
        updateSize(animated)
    end

    local function rebuild()
        for _, entry in pairs(buttons) do
            entry.Button:Destroy()
        end
        buttons = {}
        for index, option in ipairs(options) do
            local button = create("TextButton", {
                Text = "", AutoButtonColor = false, BorderSizePixel = 0, BackgroundTransparency = 1,
                Size = UDim2.new(1, 0, 0, OPTION_HEIGHT), LayoutOrder = index, Parent = list,
            }, {corner(6)})
            local label = create("TextLabel", {
                BackgroundTransparency = 1, Text = option, FontFace = FONT, TextSize = 13,
                TextXAlignment = Enum.TextXAlignment.Left, TextTruncate = Enum.TextTruncate.AtEnd,
                Position = UDim2.fromOffset(12, 0), Size = UDim2.new(1, -40, 1, 0), Parent = button,
            })
            local check = create("ImageLabel", {
                BackgroundTransparency = 1, Image = resolveIcon("check") or "", ImageTransparency = 1,
                AnchorPoint = Vector2.new(1, 0.5), Position = UDim2.new(1, -10, 0.5, 0),
                Size = UDim2.fromOffset(14, 14), Parent = button,
            })
            buttons[option] = {Button = button, Label = label, Check = check}
            win:_connect(button.Activated, function()
                choose(option)
            end)
        end
        applyFilter(false)
        renderOptions(false)
    end

    function Dropdown:Get()
        return getValue()
    end
    function Dropdown:Set(value, silent)
        selected = {}
        if type(value) == "table" then
            for _, option in ipairs(value) do
                if multi or next(selected) == nil then
                    selected[tostring(option)] = true
                end
            end
        elseif value ~= nil then
            selected[tostring(value)] = true
        end
        for option in pairs(selected) do
            if not buttons[option] then
                selected[option] = nil
            end
        end
        renderOptions(true)
        renderSummary()
        if opts.Flag then
            Library.Flags[opts.Flag] = getValue()
        end
        if not silent then
            fire(callback, getValue())
        end
    end
    function Dropdown:Refresh(newOptions, keepSelection)
        options = {}
        for _, item in ipairs(newOptions or {}) do
            table.insert(options, tostring(item))
        end
        local previous = selected
        selected = {}
        rebuild()
        if keepSelection ~= false then
            for option in pairs(previous) do
                if buttons[option] then
                    selected[option] = true
                end
            end
        end
        renderOptions(false)
        renderSummary()
    end
    function Dropdown:Open()
        setOpen(true)
    end
    function Dropdown:Close()
        setOpen(false)
    end
    function Dropdown:SetCallback(newCallback)
        callback = newCallback
    end

    rebuild()
    if opts.Default ~= nil then
        Dropdown:Set(opts.Default, true)
    end
    renderSummary()
    if opts.Flag then
        Library.Flags[opts.Flag] = getValue()
    end
    if searchBox then
        win:_connect(searchBox:GetPropertyChangedSignal("Text"), function()
            applyFilter(true)
        end)
    end
    win:_connect(header.Activated, function()
        setOpen(not isOpen)
    end)
    attachCommon(Dropdown, row, title)
    table.insert(self.Elements, Dropdown)
    return Dropdown
end

-- ============================================================
--  CreateColorPicker
-- ============================================================
function TabClass:CreateColorPicker(opts)
    opts = norm(opts)
    local win = self.Window
    local tab = self
    local callback = getCallback(opts)
    local color = opts.Default or opts.Color or opts.Value or rgb(255, 255, 255)
    if type(color) == "string" then
        local ok, parsed = pcall(Color3.fromHex, color)
        color = ok and parsed or rgb(255, 255, 255)
    end
    local h, s, v = color:ToHSV()

    local row = newRow(self, 46)
    local header = create("TextButton", {
        Text = "", AutoButtonColor = false, BackgroundTransparency = 1,
        Size = UDim2.new(1, 0, 0, 46), Parent = row,
    })
    local title = addTitle(win, header, opts, 70)
    local swatch = create("Frame", {
        BorderSizePixel = 0, BackgroundColor3 = color, AnchorPoint = Vector2.new(1, 0.5),
        Position = UDim2.new(1, -12, 0.5, 0), Size = UDim2.fromOffset(36, 22), Parent = header,
    }, {corner(6)})
    addStroke(win, swatch)

    -- Saturation / value square
    local svBox = create("Frame", {
        BorderSizePixel = 0, Position = UDim2.fromOffset(8, 54), Size = UDim2.new(1, -16, 0, 120),
        ClipsDescendants = true, Parent = row,
    }, {corner(6)})
    create("Frame", {
        BorderSizePixel = 0, BackgroundColor3 = rgb(255, 255, 255), Size = UDim2.fromScale(1, 1), Parent = svBox,
    }, {corner(6), create("UIGradient", {
        Transparency = NumberSequence.new({NumberSequenceKeypoint.new(0, 0), NumberSequenceKeypoint.new(1, 1)}),
    })})
    create("Frame", {
        BorderSizePixel = 0, BackgroundColor3 = rgb(0, 0, 0), Size = UDim2.fromScale(1, 1), Parent = svBox,
    }, {corner(6), create("UIGradient", {
        Rotation = 90,
        Transparency = NumberSequence.new({NumberSequenceKeypoint.new(0, 1), NumberSequenceKeypoint.new(1, 0)}),
    })})
    local svCursor = create("Frame", {
        BorderSizePixel = 0, BackgroundTransparency = 1, AnchorPoint = Vector2.new(0.5, 0.5),
        Size = UDim2.fromOffset(14, 14), Parent = svBox,
    }, {corner(FULL), create("UIStroke", {
        Color = rgb(255, 255, 255), Thickness = 2, ApplyStrokeMode = Enum.ApplyStrokeMode.Border,
    })})
    local svHit = create("TextButton", {
        Text = "", AutoButtonColor = false, BackgroundTransparency = 1, Size = UDim2.fromScale(1, 1),
        ZIndex = 5, Parent = svBox,
    })

    -- Hue bar
    local hueBar = create("Frame", {
        BorderSizePixel = 0, BackgroundColor3 = rgb(255, 255, 255),
        Position = UDim2.fromOffset(8, 182), Size = UDim2.new(1, -16, 0, 14), Parent = row,
    }, {corner(7), create("UIGradient", {
        Color = ColorSequence.new({
            ColorSequenceKeypoint.new(0, rgb(255, 0, 0)),
            ColorSequenceKeypoint.new(1 / 6, rgb(255, 255, 0)),
            ColorSequenceKeypoint.new(2 / 6, rgb(0, 255, 0)),
            ColorSequenceKeypoint.new(3 / 6, rgb(0, 255, 255)),
            ColorSequenceKeypoint.new(4 / 6, rgb(0, 0, 255)),
            ColorSequenceKeypoint.new(5 / 6, rgb(255, 0, 255)),
            ColorSequenceKeypoint.new(1, rgb(255, 0, 0)),
        }),
    })})
    local hueCursor = create("Frame", {
        BorderSizePixel = 0, BackgroundTransparency = 1, AnchorPoint = Vector2.new(0.5, 0.5),
        Size = UDim2.fromOffset(10, 20), Parent = hueBar,
    }, {corner(5), create("UIStroke", {
        Color = rgb(255, 255, 255), Thickness = 2, ApplyStrokeMode = Enum.ApplyStrokeMode.Border,
    })})
    local hueHit = create("TextButton", {
        Text = "", AutoButtonColor = false, BackgroundTransparency = 1, Size = UDim2.fromScale(1, 1),
        ZIndex = 5, Parent = hueBar,
    })

    -- Hex input
    local hexBox = create("TextBox", {
        NoTr = true, Text = "", PlaceholderText = "#RRGGBB", ClearTextOnFocus = false, FontFace = FONT, TextSize = 13,
        TextXAlignment = Enum.TextXAlignment.Left, BorderSizePixel = 0,
        Position = UDim2.fromOffset(8, 204), Size = UDim2.new(1, -16, 0, 30), Parent = row,
    }, {corner(6), pad(10, 10, 0, 0)})
    win:_bind(hexBox, "BackgroundColor3", "Panel")
    win:_bind(hexBox, "TextColor3", "Text")
    win:_bind(hexBox, "PlaceholderColor3", "Muted")

    local ColorPicker = {Instance = row, Type = "ColorPicker"}
    local isOpen = false

    local function render(silent)
        color = Color3.fromHSV(h, s, v)
        svBox.BackgroundColor3 = Color3.fromHSV(h, 1, 1)
        svCursor.Position = UDim2.new(s, 0, 1 - v, 0)
        hueCursor.Position = UDim2.new(h, 0, 0.5, 0)
        swatch.BackgroundColor3 = color
        hexBox.Text = toHex(color)
        if opts.Flag then
            Library.Flags[opts.Flag] = color
        end
        if not silent then
            fire(callback, color)
        end
    end

    function ColorPicker:Set(value, silent)
        if type(value) == "string" then
            local ok, parsed = pcall(Color3.fromHex, value)
            if not ok then
                return
            end
            value = parsed
        end
        if typeof(value) ~= "Color3" then
            return
        end
        h, s, v = value:ToHSV()
        render(silent)
    end
    function ColorPicker:Get()
        return color
    end
    function ColorPicker:SetCallback(newCallback)
        callback = newCallback
    end
    function ColorPicker:Open()
        isOpen = true
        tween(row, {Size = UDim2.new(1, 0, 0, 244)}, 0.2, "size")
    end
    function ColorPicker:Close()
        isOpen = false
        tween(row, {Size = UDim2.new(1, 0, 0, 46)}, 0.2, "size")
    end

    bindDrag(win, svHit, {
        Start = function(position)
            lockScroll(tab, true)
            s = math.clamp((position.X - svBox.AbsolutePosition.X) / math.max(svBox.AbsoluteSize.X, 1), 0, 1)
            v = 1 - math.clamp((position.Y - svBox.AbsolutePosition.Y) / math.max(svBox.AbsoluteSize.Y, 1), 0, 1)
            render(false)
        end,
        Move = function(position)
            s = math.clamp((position.X - svBox.AbsolutePosition.X) / math.max(svBox.AbsoluteSize.X, 1), 0, 1)
            v = 1 - math.clamp((position.Y - svBox.AbsolutePosition.Y) / math.max(svBox.AbsoluteSize.Y, 1), 0, 1)
            render(false)
        end,
        Finish = function()
            lockScroll(tab, false)
        end,
    })
    bindDrag(win, hueHit, {
        Start = function(position)
            lockScroll(tab, true)
            h = math.clamp((position.X - hueBar.AbsolutePosition.X) / math.max(hueBar.AbsoluteSize.X, 1), 0, 1)
            render(false)
        end,
        Move = function(position)
            h = math.clamp((position.X - hueBar.AbsolutePosition.X) / math.max(hueBar.AbsoluteSize.X, 1), 0, 1)
            render(false)
        end,
        Finish = function()
            lockScroll(tab, false)
        end,
    })
    win:_connect(hexBox.FocusLost, function()
        local text = hexBox.Text
        if text:sub(1, 1) ~= "#" then
            text = "#" .. text
        end
        local ok, parsed = pcall(Color3.fromHex, text)
        if ok and typeof(parsed) == "Color3" then
            h, s, v = parsed:ToHSV()
            render(false)
        else
            hexBox.Text = toHex(color)
        end
    end)
    win:_connect(header.Activated, function()
        if isOpen then
            ColorPicker:Close()
        else
            ColorPicker:Open()
        end
    end)

    render(true)
    attachCommon(ColorPicker, row, title)
    table.insert(self.Elements, ColorPicker)
    return ColorPicker
end

-- ============================================================
--  CreateLabel
-- ============================================================
function TabClass:CreateLabel(opts)
    opts = norm(opts, "Text")
    local win = self.Window
    self._order += 1
    local holder = create("Frame", {
        BackgroundTransparency = 1, Size = UDim2.new(1, 0, 0, 0), AutomaticSize = Enum.AutomaticSize.Y,
        LayoutOrder = self._order, Parent = self.Page,
    }, {create("UISizeConstraint", {MinSize = Vector2.new(0, 22)})})
    local x = 2
    local iconId = resolveIcon(opts.Icon)
    if iconId then
        local img = create("ImageLabel", {
            BackgroundTransparency = 1, Image = iconId,
            Position = UDim2.fromOffset(2, 3), Size = UDim2.fromOffset(16, 16), Parent = holder,
        })
        win:_bind(img, "ImageColor3", "Muted")
        x = 26
    end
    local label = create("TextLabel", {
        BackgroundTransparency = 1, Text = opts.Text or opts.Name or opts.Title or "Label",
        FontFace = FONT, TextSize = 14, TextWrapped = true, TextXAlignment = Enum.TextXAlignment.Left,
        TextYAlignment = Enum.TextYAlignment.Top,
        Position = UDim2.fromOffset(x, 2), Size = UDim2.new(1, -(x + 2), 0, 0),
        AutomaticSize = Enum.AutomaticSize.Y, Parent = holder,
    })
    win:_bind(label, "TextColor3", "Muted")

    local Label = {Instance = holder, Type = "Label"}
    function Label:SetText(text)
        label.Text = text
    end
    function Label:Get()
        return label.Text
    end
    attachCommon(Label, holder, label)
    function Label:SetName(text)
        label.Text = text
    end
    function Label:SetVisible(visible)
        holder.Visible = visible
    end
    table.insert(self.Elements, Label)
    return Label
end

-- ============================================================
--  CreateCardLabel
-- ============================================================
function TabClass:CreateCardLabel(opts)
    opts = norm(opts, "Title")
    local win = self.Window
    self._order += 1
    local card = create("Frame", {
        BorderSizePixel = 0, Size = UDim2.new(1, 0, 0, 0), AutomaticSize = Enum.AutomaticSize.Y,
        LayoutOrder = self._order, Parent = self.Page,
    }, {corner(8), create("UISizeConstraint", {MinSize = Vector2.new(0, 56)})})
    win:_bind(card, "BackgroundColor3", "Field")
    addStroke(win, card)

    local x = 14
    local iconId = resolveIcon(opts.Icon)
    if iconId then
        local badge = create("Frame", {
            BorderSizePixel = 0, Position = UDim2.fromOffset(12, 12), Size = UDim2.fromOffset(32, 32), Parent = card,
        }, {corner(8)})
        win:_bind(badge, "BackgroundColor3", "Hover")
        local img = create("ImageLabel", {
            BackgroundTransparency = 1, Image = iconId, AnchorPoint = Vector2.new(0.5, 0.5),
            Position = UDim2.fromScale(0.5, 0.5), Size = UDim2.fromOffset(18, 18), Parent = badge,
        })
        win:_bind(img, "ImageColor3", "Text")
        x = 56
    end

    local body = create("Frame", {
        BackgroundTransparency = 1, Position = UDim2.fromOffset(x, 0),
        Size = UDim2.new(1, -(x + 14), 0, 0), AutomaticSize = Enum.AutomaticSize.Y, Parent = card,
    }, {listLayout(2), pad(0, 0, 12, 12)})
    local titleLabel = create("TextLabel", {
        BackgroundTransparency = 1, Text = opts.Title or opts.Name or "Card",
        FontFace = FONT_MEDIUM, TextSize = 14, TextWrapped = true, LayoutOrder = 1,
        TextXAlignment = Enum.TextXAlignment.Left, Size = UDim2.new(1, 0, 0, 0),
        AutomaticSize = Enum.AutomaticSize.Y, Parent = body,
    })
    win:_bind(titleLabel, "TextColor3", "Text")
    local contentText = opts.Content or opts.Description or opts.Text or ""
    local contentLabel = create("TextLabel", {
        BackgroundTransparency = 1, Text = contentText, FontFace = FONT, TextSize = 13, TextWrapped = true,
        LayoutOrder = 2, TextXAlignment = Enum.TextXAlignment.Left, Visible = contentText ~= "",
        Size = UDim2.new(1, 0, 0, 0), AutomaticSize = Enum.AutomaticSize.Y, Parent = body,
    })
    win:_bind(contentLabel, "TextColor3", "Muted")

    local Card = {Instance = card, Type = "CardLabel"}
    function Card:SetTitle(text)
        titleLabel.Text = text
    end
    function Card:SetContent(text)
        contentLabel.Text = text
        contentLabel.Visible = text ~= ""
    end
    function Card:SetName(text)
        titleLabel.Text = text
    end
    function Card:SetVisible(visible)
        card.Visible = visible
    end
    function Card:Destroy()
        card:Destroy()
    end
    table.insert(self.Elements, Card)
    return Card
end

-- ============================================================
--  CreateSection / CreateDivider
-- ============================================================
function TabClass:CreateSection(opts)
    opts = norm(opts)
    local win = self.Window
    self._order += 1
    local holder = create("Frame", {
        BackgroundTransparency = 1, Size = UDim2.new(1, 0, 0, 30),
        LayoutOrder = self._order, Parent = self.Page,
    })
    local label = create("TextLabel", {
        BackgroundTransparency = 1, Text = opts.Name or opts.Title or opts.Text or "Section",
        FontFace = FONT_MEDIUM, TextSize = 13, TextXAlignment = Enum.TextXAlignment.Left,
        Position = UDim2.fromOffset(2, 8), Size = UDim2.fromOffset(0, 18),
        AutomaticSize = Enum.AutomaticSize.X, Parent = holder,
    })
    win:_bind(label, "TextColor3", "Muted")
    local line = create("Frame", {BorderSizePixel = 0, Parent = holder})
    win:_bind(line, "BackgroundColor3", "Border")

    -- the line fills whatever is left of the row after the text
    local function place()
        local x = 2
        if label.Text ~= "" then
            x = 2 + math.ceil(label.TextBounds.X) + 10
        end
        line.Position = UDim2.fromOffset(x, 17)
        line.Size = UDim2.new(1, -(x + 2), 0, 1)
    end
    win:_connect(label:GetPropertyChangedSignal("TextBounds"), place)
    place()

    local Section = {Instance = holder, Type = "Section"}
    function Section:SetName(text)
        label.Text = text
        place()
    end
    function Section:SetVisible(visible)
        holder.Visible = visible
    end
    function Section:Destroy()
        holder:Destroy()
    end
    table.insert(self.Elements, Section)
    return Section
end

function TabClass:CreateDivider(opts)
    opts = norm(opts)
    local win = self.Window
    self._order += 1
    local holder = create("Frame", {
        BackgroundTransparency = 1, Size = UDim2.new(1, 0, 0, opts.Height or 9),
        LayoutOrder = self._order, Parent = self.Page,
    })
    local line = create("Frame", {
        BorderSizePixel = 0, AnchorPoint = Vector2.new(0, 0.5), Position = UDim2.new(0, 0, 0.5, 0),
        Size = UDim2.new(1, 0, 0, 1), Parent = holder,
    })
    win:_bind(line, "BackgroundColor3", "Border")

    local Divider = {Instance = holder, Type = "Divider"}
    function Divider:SetVisible(visible)
        holder.Visible = visible
    end
    function Divider:Destroy()
        holder:Destroy()
    end
    table.insert(self.Elements, Divider)
    return Divider
end

-- ============================================================
--  CreateInput (TextBox)
--  Callback(text, enterPressed) fires when the box loses focus and the text changed (or Enter was
--  pressed). OnChanged(text) fires on every keystroke.
--  Options: Placeholder, Default, Width, Numeric, MaxLength, ClearTextOnFocus, Flag
-- ============================================================
function TabClass:CreateInput(opts)
    opts = norm(opts)
    local win = self.Window
    local callback = getCallback(opts)
    local boxWidth = opts.Width or 170
    local numeric = opts.Numeric and true or false
    local maxLength = opts.MaxLength

    local row = newRow(self, 46)
    local title = addTitle(win, row, opts, boxWidth + 24)
    local box = create("TextBox", {
        Text = "", PlaceholderText = opts.Placeholder or "Type here...",
        ClearTextOnFocus = opts.ClearTextOnFocus == true, FontFace = FONT, TextSize = 13,
        TextXAlignment = Enum.TextXAlignment.Left, TextTruncate = Enum.TextTruncate.AtEnd,
        BorderSizePixel = 0, AnchorPoint = Vector2.new(1, 0.5), Position = UDim2.new(1, -8, 0.5, 0),
        Size = UDim2.fromOffset(boxWidth, 30), Parent = row,
    }, {corner(6), pad(10, 10, 0, 0)})
    win:_bind(box, "BackgroundColor3", "Panel")
    win:_bind(box, "TextColor3", "Text")
    win:_bind(box, "PlaceholderColor3", "Muted")
    local stroke = addStroke(win, box)

    local value = ""
    local Input = {Instance = row, Type = "Input"}

    local function clean(text)
        text = tostring(text or "")
        if numeric then
            text = (text:gsub("[^%d%.%-]", ""))
        end
        if maxLength and #text > maxLength then
            text = text:sub(1, maxLength)
        end
        return text
    end
    local function store(text)
        value = text
        if opts.Flag then
            Library.Flags[opts.Flag] = value
        end
    end

    function Input:Set(text, silent)
        text = clean(text)
        local changed = text ~= value
        box.Text = text
        store(text)
        if changed and not silent then
            fire(callback, value, false)
        end
    end
    function Input:Get()
        return value
    end
    function Input:SetPlaceholder(text)
        box.PlaceholderText = text
    end
    function Input:Focus()
        box:CaptureFocus()
    end
    function Input:SetCallback(newCallback)
        callback = newCallback
    end

    win:_connect(box:GetPropertyChangedSignal("Text"), function()
        local cleaned = clean(box.Text)
        if cleaned ~= box.Text then
            box.Text = cleaned
            return
        end
        if opts.OnChanged then
            fire(opts.OnChanged, cleaned)
        end
    end)
    win:_connect(box.Focused, function()
        tween(stroke, {Color = win.Theme.Accent}, 0.14, "color")
    end)
    win:_connect(box.FocusLost, function(enterPressed)
        tween(stroke, {Color = win.Theme.Border}, 0.14, "color")
        local text = clean(box.Text)
        box.Text = text
        local changed = text ~= value
        store(text)
        if changed or enterPressed then
            fire(callback, text, enterPressed)
        end
    end)

    local initial = clean(opts.Default or opts.Value or opts.CurrentValue or "")
    box.Text = initial
    store(initial)
    attachCommon(Input, row, title)
    table.insert(self.Elements, Input)
    return Input
end

-- ============================================================
--  CreateKeybind
--  Callback(key)   fires when the bound key is pressed
--  OnChanged(key)  fires when the user (or :Set) picks another key
--  Click the pill, press a key. Esc cancels, Backspace clears.
-- ============================================================
function TabClass:CreateKeybind(opts)
    opts = norm(opts)
    local win = self.Window
    local callback = getCallback(opts)

    local row = newRow(self, 46, "TextButton")
    local title = addTitle(win, row, opts, 130)
    local pill = create("TextLabel", {
        NoTr = true, BorderSizePixel = 0, Text = "None", FontFace = FONT_MEDIUM, TextSize = 13,
        AnchorPoint = Vector2.new(1, 0.5), Position = UDim2.new(1, -8, 0.5, 0),
        Size = UDim2.fromOffset(0, 30), AutomaticSize = Enum.AutomaticSize.X, Parent = row,
    }, {corner(6), pad(14, 14, 0, 0), create("UISizeConstraint", {MinSize = Vector2.new(64, 30)})})
    win:_bind(pill, "BackgroundColor3", "Panel")
    win:_bind(pill, "TextColor3", "Muted")
    local pillStroke = addStroke(win, pill)
    hoverRow(win, row)

    local key = nil
    local listening = false
    local cancelStamp = 0
    local Keybind = {Instance = row, Type = "Keybind"}

    local function parseKey(input)
        if typeof(input) == "EnumItem" and input.EnumType == Enum.KeyCode then
            return input
        end
        if type(input) == "string" then
            local ok, found = pcall(function()
                return Enum.KeyCode[input]
            end)
            if ok and found then
                return found
            end
        end
        return nil
    end

    local function render()
        local theme = win.Theme
        pill.Text = listening and "..." or (key and key.Name or I18N.translate("None"))
        tween(pill, {TextColor3 = listening and theme.Text or theme.Muted}, 0.12, "color")
        tween(pillStroke, {Color = listening and theme.Accent or theme.Border}, 0.12, "color")
    end
    win:_refresher(render)

    local function stopListening()
        if not listening then
            return
        end
        listening = false
        cancelStamp = os.clock()
        if win._cancelCapture == stopListening then
            win._cancelCapture = nil
        end
        -- deferred, so the same key press can't also reach the window toggle key
        task.defer(function()
            if not win._cancelCapture then
                win._capturing = false
            end
        end)
        render()
    end
    local function startListening()
        if listening or os.clock() - cancelStamp < 0.25 then
            return
        end
        if win._cancelCapture then
            win._cancelCapture()
        end
        listening = true
        win._capturing = true
        win._cancelCapture = stopListening
        render()
    end

    function Keybind:Set(newKey, silent)
        local parsed = parseKey(newKey)
        local changed = parsed ~= key
        key = parsed
        if opts.Flag then
            Library.Flags[opts.Flag] = key
        end
        render()
        if changed and not silent and opts.OnChanged then
            fire(opts.OnChanged, key)
        end
    end
    function Keybind:Get()
        return key
    end
    function Keybind:GetName()
        return key and key.Name or "None"
    end
    function Keybind:SetCallback(newCallback)
        callback = newCallback
    end

    win:_connect(UserInputService.InputBegan, function(input, processed)
        if listening then
            if input.UserInputType == Enum.UserInputType.Keyboard then
                if input.KeyCode == Enum.KeyCode.Escape then
                    stopListening()
                elseif input.KeyCode == Enum.KeyCode.Backspace then
                    Keybind:Set(nil)
                    stopListening()
                elseif input.KeyCode ~= Enum.KeyCode.Unknown then
                    Keybind:Set(input.KeyCode)
                    stopListening()
                end
            elseif isPress(input) then
                stopListening() -- clicking anywhere else cancels
            end
        elseif key and not processed and not win._capturing and input.KeyCode == key then
            fire(callback, key)
        end
    end)
    win:_connect(row.Activated, function()
        startListening()
    end)

    key = parseKey(opts.Default or opts.Value or opts.Key or opts.CurrentValue)
    if opts.Flag then
        Library.Flags[opts.Flag] = key
    end
    render()
    attachCommon(Keybind, row, title)
    table.insert(self.Elements, Keybind)
    return Keybind
end

-- ============================================================
--  VideoOptions + CreateVideo
--
--  Roblox's VideoFrame can only play rbxassetid videos or local files, so for a web link NullUI
--  downloads the file with the executor (request + writefile), then plays it through getcustomasset.
--  Needs an executor with writefile + getcustomasset. mp4 / webm only.
--
--    From:  VideoOptions.From.URL("https://.../video.mp4")   (also auto-detects YouTube links,
--                                                              rbxassetid and local files)
--           VideoOptions.From.YouTube("https://youtu.be/xxxx" or "xxxx")
--           VideoOptions.From.Asset(123456789)
--           VideoOptions.From.File("myvideo.mp4")            (file inside the executor workspace)
--    Duration: VideoOptions.Duration.DefaultDuration         (whole video)
--           VideoOptions.Duration.DurationTime("1:30")       (video ends at 1:30)
--           VideoOptions.Duration.DurationTime("0:10-1:30")  (only play the clip 0:10 -> 1:30)
-- ============================================================
local VideoOptions = {From = {}, Duration = {}}

local function parseTime(value)
    if type(value) == "number" then
        return math.max(value, 0)
    end
    if type(value) ~= "string" then
        return nil
    end
    value = (value:gsub("%s", ""))
    if value == "" then
        return nil
    end
    local total, count = 0, 0
    for part in value:gmatch("[^:]+") do
        local number = tonumber(part)
        if not number then
            return nil
        end
        total = total * 60 + number
        count += 1
        if count > 3 then
            return nil
        end
    end
    return math.max(total, 0)
end

local function formatTime(seconds)
    seconds = math.max(math.floor((seconds or 0) + 0.5), 0)
    local h = seconds // 3600
    local m = (seconds % 3600) // 60
    local s = seconds % 60
    if h > 0 then
        return string.format("%d:%02d:%02d", h, m, s)
    end
    return string.format("%d:%02d", m, s)
end

local DEFAULT_DURATION = {Kind = "Default"}
VideoOptions.Duration.DefaultDuration = DEFAULT_DURATION

function VideoOptions.Duration.DurationTime(value)
    if type(value) == "table" and value.Kind then
        return value
    end
    if type(value) == "string" then
        local a, b = value:match("^%s*([%d:%.]+)%s*%-%s*([%d:%.]+)%s*$")
        if a then
            local startTime, endTime = parseTime(a), parseTime(b)
            if startTime and endTime and endTime > startTime then
                return {Kind = "Time", Start = startTime, End = endTime}
            end
            warn("[NullUI] Duration range nggak valid: " .. value)
            return DEFAULT_DURATION
        end
    end
    local seconds = parseTime(value)
    if seconds and seconds > 0 then
        return {Kind = "Time", Start = 0, End = seconds}
    end
    warn("[NullUI] Duration nggak valid: " .. tostring(value) .. " (pakai format \"1:30\" atau detik)")
    return DEFAULT_DURATION
end
VideoOptions.Duration.Time = VideoOptions.Duration.DurationTime

local function normalizeDuration(value)
    if value == nil then
        return DEFAULT_DURATION
    end
    return VideoOptions.Duration.DurationTime(value)
end

local function sourceMaker(kind)
    return function(value, extra)
        return {Kind = kind, Value = value, Extra = extra}
    end
end
VideoOptions.From.URL = sourceMaker("URL")
VideoOptions.From.YouTube = sourceMaker("YouTube")
VideoOptions.From.Asset = sourceMaker("Asset")
VideoOptions.From.File = sourceMaker("File")

Library.VideoOptions = VideoOptions

-- ---- source helpers --------------------------------------------------------------------------
local function extractYouTubeId(text, allowBare)
    local id = text:match("youtu%.be/([%w_%-]+)")
        or text:match("youtube%.com/watch%?[^#]*v=([%w_%-]+)")
        or text:match("youtube%.com/shorts/([%w_%-]+)")
        or text:match("youtube%.com/embed/([%w_%-]+)")
        or text:match("youtube%.com/live/([%w_%-]+)")
    if id then
        return id
    end
    if allowBare and #text == 11 and not text:find("[^%w_%-]") then
        return text
    end
    return nil
end

local function normalizeSource(source)
    if type(source) == "string" then
        return {Kind = "URL", Value = source}
    end
    if type(source) == "number" then
        return {Kind = "Asset", Value = tostring(source)}
    end
    return source
end

-- returns kind ("Asset" | "File" | "YouTube" | "Direct"), value
local function classifySource(source)
    local value = tostring(source.Value or "")
    if source.Kind == "Asset" then
        return "Asset", value
    elseif source.Kind == "File" then
        return "File", value
    end
    local youtubeId = extractYouTubeId(value, source.Kind == "YouTube")
    if youtubeId then
        return "YouTube", youtubeId
    end
    if value:match("^rbxassetid://") or value:match("^rbxasset://") or value:match("^%d+$") then
        return "Asset", value
    end
    if value:match("^https?://") then
        return "Direct", value
    end
    return "File", value
end

local function getRequestFn()
    local fn
    pcall(function()
        fn = request or http_request or (syn and syn.request) or (http and http.request)
            or (fluxus and fluxus.request)
    end)
    return fn
end

local function getAssetFn()
    local fn
    pcall(function()
        if type(getcustomasset) == "function" then
            fn = getcustomasset
        elseif type(getsynasset) == "function" then
            fn = getsynasset
        end
    end)
    return fn
end

local function httpGet(url)
    local requestFn = getRequestFn()
    if requestFn then
        local ok, response = pcall(requestFn, {
            Url = url, Method = "GET", Headers = {["User-Agent"] = "Mozilla/5.0"},
        })
        if not ok then
            return nil, tostring(response)
        end
        if type(response) == "table" then
            local code = response.StatusCode or response.status_code
            if type(code) == "number" and code >= 400 then
                return nil, "HTTP " .. tostring(code)
            end
            if response.Body then
                return response.Body
            end
        end
    end
    local ok, body = pcall(function()
        return game:HttpGet(url)
    end)
    if ok then
        return body
    end
    return nil, tostring(body)
end

local function jsonDecode(body)
    local ok, data = pcall(function()
        return HttpService:JSONDecode(body)
    end)
    if ok then
        return data
    end
    return nil
end

local function qualityNumber(label)
    return tonumber(tostring(label or ""):match("(%d+)")) or 0
end

local function makePicker(maxQuality)
    return function(streams)
        local best, bestHeight, lowest, lowestHeight
        for _, stream in ipairs(streams) do
            local height = stream.height or 0
            if height <= maxQuality and (not best or height > bestHeight) then
                best, bestHeight = stream.url, height
            end
            if not lowest or height < lowestHeight then
                lowest, lowestHeight = stream.url, height
            end
        end
        return best or lowest
    end
end

-- YouTube doesn't hand out direct file links, so these resolvers ask public Piped / Invidious
-- instances for a ready-made (video + audio) stream. Public instances come and go: add your own
-- with table.insert(NullUI.VideoResolvers, function(videoId, ctx) ... return url end)
-- ctx = {MaxQuality = number, Http = function(url) -> body, Pick = function(streams) -> url}
local PIPED_HOSTS = {
    "https://pipedapi.kavin.rocks",
    "https://pipedapi.adminforge.de",
    "https://api.piped.private.coffee",
}
local INVIDIOUS_HOSTS = {
    "https://inv.nadeko.net",
    "https://yewtu.be",
    "https://invidious.nerdvpn.net",
}

Library.VideoResolvers = {
    function(id, ctx)
        local lastError = "Piped: nggak ada instance yang jawab"
        for _, host in ipairs(PIPED_HOSTS) do
            local body, err = ctx.Http(host .. "/streams/" .. id)
            local data = body and jsonDecode(body)
            if type(data) == "table" and type(data.videoStreams) == "table" then
                local streams = {}
                for _, stream in ipairs(data.videoStreams) do
                    if stream.videoOnly == false and stream.url then
                        table.insert(streams, {url = stream.url, height = stream.height or qualityNumber(stream.quality)})
                    end
                end
                local picked = ctx.Pick(streams)
                if picked then
                    return picked
                end
                lastError = "Piped: nggak ada stream video+audio"
            else
                lastError = "Piped: " .. tostring(err or "respon nggak valid")
            end
        end
        return nil, lastError
    end,
    function(id, ctx)
        local lastError = "Invidious: nggak ada instance yang jawab"
        for _, host in ipairs(INVIDIOUS_HOSTS) do
            local body, err = ctx.Http(host .. "/api/v1/videos/" .. id .. "?fields=formatStreams")
            local data = body and jsonDecode(body)
            if type(data) == "table" and type(data.formatStreams) == "table" then
                local streams = {}
                for _, stream in ipairs(data.formatStreams) do
                    if stream.url then
                        table.insert(streams, {url = stream.url, height = qualityNumber(stream.qualityLabel)})
                    end
                end
                local picked = ctx.Pick(streams)
                if picked then
                    return picked
                end
                lastError = "Invidious: nggak ada stream"
            else
                lastError = "Invidious: " .. tostring(err or "respon nggak valid")
            end
        end
        return nil, lastError
    end,
}

local function resolveYouTube(id, opts)
    local ctx = {
        MaxQuality = opts.Quality or 480,
        Http = httpGet,
    }
    ctx.Pick = makePicker(ctx.MaxQuality)
    local resolvers = Library.VideoResolvers
    if type(opts.Resolver) == "function" then
        resolvers = {opts.Resolver}
    end
    local lastError = "YouTube nggak bisa di-resolve"
    for _, resolver in ipairs(resolvers) do
        local ok, url, err = pcall(resolver, id, ctx)
        if ok and type(url) == "string" and url ~= "" then
            return url
        end
        lastError = ok and tostring(err or lastError) or tostring(url)
    end
    return nil, lastError
end

-- ---- download + cache ------------------------------------------------------------------------
local function hashKey(text)
    local h = 5381
    for index = 1, #text do
        h = (h * 33 + text:byte(index)) % 4294967296
    end
    return string.format("%08x", h)
end

local function sniffVideo(body)
    if body:sub(1, 4) == "\26\69\223\163" then
        return ".webm"
    end
    if body:sub(5, 8) == "ftyp" then
        return ".mp4"
    end
    return nil
end

local function toAsset(path)
    local assetFn = getAssetFn()
    if not assetFn then
        return nil, "Executor lu nggak support getcustomasset"
    end
    local ok, result = pcall(assetFn, path)
    if ok and result then
        return result
    end
    return nil, "getcustomasset gagal: " .. tostring(result)
end

local function ensureVideoFolder()
    pcall(function()
        if type(isfolder) == "function" and type(makefolder) == "function" then
            if not isfolder("NullUI") then
                makefolder("NullUI")
            end
            if not isfolder("NullUI/videos") then
                makefolder("NullUI/videos")
            end
        end
    end)
    return "NullUI/videos/"
end

local function fetchVideoFile(url, cacheKey, status)
    if not getAssetFn() or type(writefile) ~= "function" then
        return nil, "Executor lu nggak support writefile / getcustomasset"
    end
    local base = ensureVideoFolder() .. hashKey(cacheKey)
    for _, extension in ipairs({".mp4", ".webm"}) do
        local path = base .. extension
        local ok, exists = pcall(function()
            return isfile(path)
        end)
        if ok and exists then
            local asset = toAsset(path)
            if asset then
                return asset
            end
        end
    end
    status("Downloading video...")
    local body, err = httpGet(url)
    if not body or #body < 1024 then
        return nil, "Download gagal: " .. tostring(err or "file kosong")
    end
    local extension = sniffVideo(body)
    if not extension then
        return nil, "Itu bukan file mp4/webm (atau link-nya bukan direct link)"
    end
    local path = base .. extension
    local ok, writeError = pcall(writefile, path, body)
    if not ok then
        return nil, "writefile gagal: " .. tostring(writeError)
    end
    return toAsset(path)
end

-- returns a Content string for VideoFrame.Video, or nil + error message
local function loadVideoSource(source, opts, status)
    source = normalizeSource(source)
    if type(source) ~= "table" then
        return nil, "From nggak valid"
    end
    local kind, value = classifySource(source)
    if kind == "Asset" then
        if value:match("^%d+$") then
            value = "rbxassetid://" .. value
        end
        return value
    elseif kind == "File" then
        local asset = toAsset(value)
        if asset then
            return asset
        end
        return nil, "File nggak ketemu: " .. value
    elseif kind == "YouTube" then
        status("Resolving YouTube...")
        local url, err = resolveYouTube(value, opts)
        if not url then
            return nil, err
        end
        return fetchVideoFile(url, "yt:" .. value .. ":" .. tostring(opts.Quality or 480), status)
    end
    return fetchVideoFile(value, "url:" .. value, status)
end

function Library:ClearVideoCache()
    local removed = 0
    pcall(function()
        for _, path in ipairs(listfiles("NullUI/videos")) do
            delfile(path)
            removed += 1
        end
    end)
    return removed
end

-- ---- the element -----------------------------------------------------------------------------
-- Options: Name, Icon, From, VideoDuration, AutoPlay, Loop, Sound (false = muted), Volume (0-1),
--          StartAt ("0:30"), SkipTime (seconds for the skip buttons, default 10), Quality (YouTube max
--          height, default 480), Controls (false hides the control bar), AspectRatio (default 16/9),
--          PauseWhenHidden, Resolver (custom YouTube resolver function)
-- Callback(state, info) with state = "Loaded" | "Play" | "Pause" | "Ended" | "Loop" | "Error"
-- (also OnLoaded / OnPlay / OnPause / OnEnded / OnLoop / OnError). All times are counted from the
-- start of the clip (so with DurationTime("0:10-1:30"), time 0 = 0:10 of the real video).
function TabClass:CreateVideo(opts)
    opts = norm(opts, "Name")
    opts.Name = opts.Name or opts.Title or "Video"
    local win = self.Window
    local tab = self
    local callback = getCallback(opts)
    local ratio = opts.AspectRatio or (16 / 9)
    local showControls = opts.Controls ~= false
    local skipStep = opts.SkipTime or opts.SkipStep or 10
    local HEADER, PAD, CONTROLS = 40, 8, 52

    local row = newRow(self, 300)
    local title = addTitle(win, row, opts, 16, HEADER)

    local holder = create("Frame", {
        Name = "VideoHolder", BorderSizePixel = 0, BackgroundColor3 = Color3.new(0, 0, 0),
        Position = UDim2.fromOffset(PAD, HEADER), Size = UDim2.new(1, -PAD * 2, 0, 200),
        ClipsDescendants = true, Parent = row,
    }, {corner(6)})
    local vf = create("VideoFrame", {
        Name = "Video", BackgroundTransparency = 1, Size = UDim2.fromScale(1, 1),
        Looped = false, Volume = 1, Parent = holder,
    })
    local statusLabel = create("TextLabel", {
        BackgroundTransparency = 1, Text = "", FontFace = FONT, TextSize = 13, TextWrapped = true,
        TextColor3 = rgb(210, 210, 210), Position = UDim2.fromOffset(12, 0),
        Size = UDim2.new(1, -24, 1, 0), ZIndex = 3, Parent = holder,
    })
    local clickCatcher = create("TextButton", {
        Text = "", AutoButtonColor = false, BackgroundTransparency = 1,
        Size = UDim2.fromScale(1, 1), ZIndex = 2, Parent = holder,
    })

    local controls = create("Frame", {
        BackgroundTransparency = 1, Visible = showControls,
        Size = UDim2.new(1, 0, 0, CONTROLS), Parent = row,
    })

    -- progress bar
    local progressHit = create("TextButton", {
        Text = "", AutoButtonColor = false, BackgroundTransparency = 1,
        Position = UDim2.fromOffset(PAD, 0), Size = UDim2.new(1, -PAD * 2, 0, 16), Parent = controls,
    })
    local track = create("Frame", {
        BorderSizePixel = 0, AnchorPoint = Vector2.new(0, 0.5), Position = UDim2.new(0, 0, 0.5, 0),
        Size = UDim2.new(1, 0, 0, 4), Parent = progressHit,
    }, {corner(FULL)})
    win:_bind(track, "BackgroundColor3", "Border")
    local fill = create("Frame", {BorderSizePixel = 0, Size = UDim2.new(0, 0, 1, 0), Parent = track}, {corner(FULL)})
    win:_bind(fill, "BackgroundColor3", "Accent")
    local knob = create("Frame", {
        BorderSizePixel = 0, AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.new(0, 0, 0.5, 0),
        Size = UDim2.fromOffset(10, 10), ZIndex = 2, Parent = track,
    }, {corner(FULL)})
    win:_bind(knob, "BackgroundColor3", "AccentHover")

    -- buttons
    local buttonRow = create("Frame", {
        BackgroundTransparency = 1, Position = UDim2.fromOffset(0, 20), Size = UDim2.new(1, 0, 0, 32), Parent = controls,
    })
    local function iconButton(iconName, x, fromRight, isActive)
        local button = create("TextButton", {
            Text = "", AutoButtonColor = false, BorderSizePixel = 0, BackgroundTransparency = 1,
            AnchorPoint = Vector2.new(fromRight and 1 or 0, 0),
            Position = UDim2.new(fromRight and 1 or 0, x, 0, 0), Size = UDim2.fromOffset(32, 32),
            Parent = buttonRow,
        }, {corner(6)})
        button.BackgroundColor3 = win.Theme.Hover
        local img = create("ImageLabel", {
            BackgroundTransparency = 1, Image = resolveIcon(iconName) or "",
            AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromScale(0.5, 0.5),
            Size = UDim2.fromOffset(18, 18), Parent = button,
        })
        local function restColor()
            return (isActive and isActive()) and win.Theme.Text or win.Theme.Muted
        end
        img.ImageColor3 = restColor()
        win:_connect(button.MouseEnter, function()
            tween(button, {BackgroundTransparency = 0, BackgroundColor3 = win.Theme.Hover}, 0.12, "bg")
            tween(img, {ImageColor3 = win.Theme.Text}, 0.12, "color")
        end)
        win:_connect(button.MouseLeave, function()
            tween(button, {BackgroundTransparency = 1}, 0.12, "bg")
            tween(img, {ImageColor3 = restColor()}, 0.12, "color")
        end)
        local function refresh()
            tween(img, {ImageColor3 = restColor()}, 0.12, "color")
        end
        return button, img, refresh
    end

    local loop = (opts.Loop or opts.Looped) and true or false
    local muted = opts.Sound == false
    local volume = math.clamp(tonumber(opts.Volume) or 1, 0, 1)

    local backButton = iconButton("rewind", PAD, false)
    local playButton, playIcon = iconButton("play", PAD + 36, false)
    local forwardButton = iconButton("fast-forward", PAD + 72, false)
    local muteButton, muteIcon, refreshMute = iconButton("volume-2", -PAD, true, function()
        return not (muted or volume == 0)
    end)
    local loopButton, _, refreshLoop = iconButton("repeat", -(PAD + 36), true, function()
        return loop
    end)
    local timeLabel = create("TextLabel", {
        BackgroundTransparency = 1, Text = "0:00 / 0:00", FontFace = FONT, TextSize = 13,
        TextXAlignment = Enum.TextXAlignment.Left, Position = UDim2.fromOffset(PAD + 112, 0),
        Size = UDim2.new(1, -(PAD + 112 + PAD + 76), 1, 0), Parent = buttonRow,
    })
    win:_bind(timeLabel, "TextColor3", "Muted")

    -- state ---------------------------------------------------------------------------------
    local Video = {Instance = row, Type = "Video"}
    local source = opts.From or opts.Source or opts.URL or opts.Url
    local duration = normalizeDuration(opts.VideoDuration or opts.Duration)
    local loaded, ended = false, false
    local wantPlay = opts.AutoPlay and true or false
    local startT, endT = 0, 0
    local scrubbing, scrubAlpha, scrubX, lastScrubSeek = false, 0, 0, 0
    local pendingSeek = parseTime(opts.StartAt)
    local loadToken = 0
    local destroyed = false
    local lastLoopStamp = 0

    local function emit(name, ...)
        fire(callback, name, ...)
        local handler = opts["On" .. name]
        if handler then
            fire(handler, ...)
        end
    end
    local function span()
        return math.max(endT - startT, 0.001)
    end
    local function relTime()
        return math.clamp(vf.TimePosition - startT, 0, span())
    end
    local function seekAbs(seconds)
        local high = endT > 0 and endT or math.huge
        vf.TimePosition = math.clamp(seconds, startT, high)
    end
    local function setStatus(text)
        statusLabel.Text = text or ""
        statusLabel.Visible = text ~= nil and text ~= ""
    end
    local function applyVolume()
        vf.Volume = muted and 0 or volume
    end
    local function renderIcons()
        playIcon.Image = resolveIcon(vf.Playing and "pause" or "play") or ""
        muteIcon.Image = resolveIcon((muted or volume == 0) and "volume-x" or "volume-2") or ""
        refreshMute()
        refreshLoop()
    end
    win:_refresher(renderIcons)
    local function renderProgress(alpha)
        alpha = math.clamp(alpha, 0, 1)
        fill.Size = UDim2.new(alpha, 0, 1, 0)
        knob.Position = UDim2.new(alpha, 0, 0.5, 0)
    end
    local function renderTime()
        local total = loaded and span() or 0
        local alpha = 0
        if scrubbing then
            alpha = scrubAlpha
        elseif loaded then
            alpha = relTime() / span()
        end
        timeLabel.Text = formatTime(alpha * total) .. " / " .. formatTime(total)
    end
    local function computeRange()
        local length = vf.TimeLength
        if duration.Kind == "Time" then
            startT = duration.Start or 0
            endT = duration.End or length
            if length > 0 then
                endT = math.min(endT, length)
                startT = math.min(startT, math.max(endT - 0.1, 0))
            end
        else
            startT, endT = 0, length
        end
    end

    local function handleEnd()
        if ended or not loaded then
            return
        end
        if loop then
            if os.clock() - lastLoopStamp < 0.3 then
                return
            end
            lastLoopStamp = os.clock()
            seekAbs(startT)
            vf:Play()
            emit("Loop")
            return
        end
        ended = true
        wantPlay = false
        vf:Pause()
        renderIcons()
        renderProgress(1)
        renderTime()
        emit("Ended")
    end

    -- loading ---------------------------------------------------------------------------------
    local function load()
        loadToken += 1
        local token = loadToken
        loaded, ended = false, false
        startT, endT = 0, 0
        pcall(function()
            vf:Pause()
        end)
        renderProgress(0)
        renderTime()
        renderIcons()
        if not source then
            setStatus("Belum ada video. Isi From = VideoOptions.From.URL(\"...\")")
            return
        end
        task.spawn(function()
            setStatus("Loading...")
            local content, err = loadVideoSource(source, opts, function(text)
                if token == loadToken and not destroyed then
                    setStatus(text)
                end
            end)
            if token ~= loadToken or destroyed then
                return
            end
            if not content then
                setStatus("Gagal: " .. tostring(err))
                emit("Error", err)
                return
            end
            vf.Video = content
            local deadline = os.clock() + 30
            while not vf.IsLoaded and os.clock() < deadline do
                task.wait(0.1)
                if token ~= loadToken or destroyed then
                    return
                end
            end
            if not vf.IsLoaded then
                setStatus("Video nggak ke-load (format / codec nggak didukung?)")
                emit("Error", "timeout")
                return
            end
            computeRange()
            loaded = true
            applyVolume()
            seekAbs(startT + math.clamp(pendingSeek or 0, 0, span()))
            pendingSeek = nil
            setStatus("")
            renderProgress(relTime() / span())
            renderTime()
            emit("Loaded", span())
            if wantPlay then
                vf:Play()
            end
        end)
    end

    -- public API ------------------------------------------------------------------------------
    local function isPlaying()
        if loaded then
            return vf.Playing
        end
        return wantPlay
    end
    function Video:Play()
        if destroyed then
            return
        end
        wantPlay = true
        if not loaded then
            return
        end
        if ended or (endT > 0 and vf.TimePosition >= endT - 0.05) then
            seekAbs(startT)
            ended = false
        end
        vf:Play()
    end
    function Video:Pause()
        wantPlay = false
        if loaded then
            vf:Pause()
        end
    end
    function Video:Toggle()
        if isPlaying() then
            Video:Pause()
        else
            Video:Play()
        end
    end
    function Video:Stop()
        Video:Pause()
        Video:Seek(0)
    end
    function Video:Seek(time)
        local seconds = parseTime(time)
        if not seconds then
            return
        end
        if not loaded then
            pendingSeek = seconds
            return
        end
        seconds = math.clamp(seconds, 0, span())
        ended = false
        seekAbs(startT + seconds)
        renderProgress(seconds / span())
        renderTime()
    end
    function Video:Skip(delta)
        delta = tonumber(delta) or skipStep
        Video:Seek(relTime() + delta)
    end
    function Video:GetTime()
        return loaded and relTime() or 0
    end
    function Video:GetDuration()
        return loaded and span() or 0
    end
    function Video:IsPlaying()
        return isPlaying()
    end
    function Video:IsLoaded()
        return loaded
    end
    function Video:SetVolume(value)
        volume = math.clamp(tonumber(value) or volume, 0, 1)
        applyVolume()
        renderIcons()
    end
    function Video:GetVolume()
        return volume
    end
    function Video:Mute()
        muted = true
        applyVolume()
        renderIcons()
    end
    function Video:Unmute()
        muted = false
        applyVolume()
        renderIcons()
    end
    function Video:ToggleMute()
        if muted then
            Video:Unmute()
        else
            Video:Mute()
        end
    end
    function Video:SetSound(enabled)
        if enabled then
            Video:Unmute()
        else
            Video:Mute()
        end
    end
    function Video:IsMuted()
        return muted
    end
    function Video:SetLoop(enabled)
        loop = enabled and true or false
        renderIcons()
    end
    function Video:GetLoop()
        return loop
    end
    function Video:SetDuration(newDuration)
        duration = normalizeDuration(newDuration)
        if loaded then
            computeRange()
            if vf.TimePosition < startT or vf.TimePosition > endT then
                seekAbs(startT)
            end
            renderTime()
        end
    end
    function Video:SetSource(newSource, newDuration)
        source = newSource
        if newDuration ~= nil then
            duration = normalizeDuration(newDuration)
        end
        load()
    end
    function Video:Reload()
        load()
    end
    function Video:SetCallback(newCallback)
        callback = newCallback
    end

    attachCommon(Video, row, title)
    function Video:Destroy()
        destroyed = true
        loadToken += 1
        pcall(function()
            vf:Pause()
        end)
        row:Destroy()
    end

    -- layout: the video keeps its aspect ratio, so the row height follows the row width ---------
    local lastWidth = 0
    local function relayout()
        local width = row.AbsoluteSize.X
        lastWidth = width
        if width <= 0 then
            width = 400
        end
        local videoHeight = math.floor(math.max(width - PAD * 2, 120) / ratio + 0.5)
        holder.Size = UDim2.new(1, -PAD * 2, 0, videoHeight)
        local total = HEADER + videoHeight + PAD
        if showControls then
            controls.Position = UDim2.fromOffset(0, HEADER + videoHeight + 10)
            total = HEADER + videoHeight + 10 + CONTROLS + PAD
        end
        row.Size = UDim2.new(1, 0, 0, total)
    end
    win:_connect(row:GetPropertyChangedSignal("AbsoluteSize"), function()
        if row.AbsoluteSize.X ~= lastWidth then
            relayout()
        end
    end)
    relayout()

    -- events ------------------------------------------------------------------------------------
    win:_connect(vf:GetPropertyChangedSignal("Playing"), function()
        renderIcons()
        if vf.Playing then
            emit("Play")
        elseif loaded and not ended then
            emit("Pause")
        end
    end)
    win:_connect(vf.Ended, function()
        handleEnd()
    end)

    local accumulator = 0
    win:_connect(RunService.Heartbeat, function(dt)
        if destroyed or not loaded then
            return
        end
        if vf.Playing and endT > 0 and vf.TimePosition >= endT - 0.03 then
            handleEnd()
        end
        accumulator += dt
        if accumulator >= 0.1 then
            accumulator = 0
            if not scrubbing and tab.Page.Visible and win._root.Visible then
                renderProgress(relTime() / span())
                renderTime()
            end
        end
    end)

    local function scrubTo(x, applyNow)
        scrubX = x
        scrubAlpha = math.clamp((x - track.AbsolutePosition.X) / math.max(track.AbsoluteSize.X, 1), 0, 1)
        renderProgress(scrubAlpha)
        renderTime()
        if loaded and (applyNow or os.clock() - lastScrubSeek > 0.15) then
            lastScrubSeek = os.clock()
            ended = false
            seekAbs(startT + scrubAlpha * span())
        end
    end
    bindDrag(win, progressHit, {
        Start = function(position)
            scrubbing = true
            lockScroll(tab, true)
            scrubTo(position.X, false)
        end,
        Move = function(position)
            scrubTo(position.X, false)
        end,
        Finish = function()
            scrubTo(scrubX, true)
            scrubbing = false
            lockScroll(tab, false)
        end,
    })

    win:_connect(clickCatcher.Activated, function()
        Video:Toggle()
    end)
    win:_connect(playButton.Activated, function()
        Video:Toggle()
    end)
    win:_connect(backButton.Activated, function()
        Video:Skip(-skipStep)
    end)
    win:_connect(forwardButton.Activated, function()
        Video:Skip(skipStep)
    end)
    win:_connect(muteButton.Activated, function()
        Video:ToggleMute()
    end)
    win:_connect(loopButton.Activated, function()
        Video:SetLoop(not loop)
    end)

    if opts.PauseWhenHidden then
        local function check()
            if loaded and vf.Playing and not (tab.Page.Visible and win._root.Visible) then
                Video:Pause()
            end
        end
        win:_connect(tab.Page:GetPropertyChangedSignal("Visible"), check)
        win:_connect(win._root:GetPropertyChangedSignal("Visible"), check)
    end

    applyVolume()
    renderIcons()
    load()
    table.insert(self.Elements, Video)
    return Video
end

-- ============================================================
--  Window-level shortcuts (auto-creates a default "Main" tab)
-- ============================================================
for _, name in ipairs({
    "CreateButton", "CreateToggle", "CreateSlider", "CreateDropdown",
    "CreateColorPicker", "CreateLabel", "CreateCardLabel",
    "CreateInput", "CreateKeybind", "CreateSection", "CreateDivider", "CreateVideo",
}) do
    WindowClass[name] = function(self, opts)
        if not self._defaultTab then
            self._defaultTab = self:CreateTab({Name = "Main", Icon = "home"})
        end
        return TabClass[name](self._defaultTab, opts)
    end
end

Library.FontLoaded = CUSTOM_FONT_OK
env.NullUI = Library
env.VideoOptions = Library.VideoOptions
return Library
