-- Options panel, in the game's Options > AddOns window.
-- Built from basic templates (check buttons and plain buttons) so that it
-- does not depend on widgets that differ from one client to another.

local _, ns = ...
local L = ns.L

local panel
local refreshers = {}

local function Tooltip(widget, text)
    if not text then return end
    widget:SetScript("OnEnter", function(self)
        GameTooltip:SetOwner(self, "ANCHOR_RIGHT")
        GameTooltip:SetText(text, nil, nil, nil, nil, true)
        GameTooltip:Show()
    end)
    widget:SetScript("OnLeave", GameTooltip_Hide)
end

-- A check button bound to a setting of the saved variables.
local function CheckBox(parent, key, label, tip, x, y)
    local box = CreateFrame("CheckButton", nil, parent, "UICheckButtonTemplate")
    box:SetSize(26, 26)
    box:SetPoint("TOPLEFT", x, y)
    local text = box:CreateFontString(nil, "ARTWORK", "GameFontHighlight")
    text:SetPoint("LEFT", box, "RIGHT", 2, 0)
    text:SetText(label)
    box:SetScript("OnClick", ns.Protect("options", function(self)
        ns.db[key] = self:GetChecked() and true or false
    end))
    Tooltip(box, tip)
    refreshers[#refreshers + 1] = function() box:SetChecked(ns.db[key]) end
    return box
end

local function Heading(parent, text, y)
    local heading = parent:CreateFontString(nil, "ARTWORK", "GameFontNormal")
    heading:SetPoint("TOPLEFT", 16, y)
    heading:SetText(text)
end

-- The interval between two automatic screenshots, with "-" and "+" buttons.
local function IntervalStepper(parent, y)
    local label = parent:CreateFontString(nil, "ARTWORK", "GameFontHighlight")
    label:SetPoint("TOPLEFT", 24, y - 4)
    label:SetText(L.INTERVAL)
    local frame = CreateFrame("Frame", nil, parent)
    frame:SetSize(110, 22)
    frame:SetPoint("LEFT", label, "RIGHT", 12, 0)
    local value = frame:CreateFontString(nil, "ARTWORK", "GameFontHighlight")
    value:SetPoint("CENTER")
    local function Show() value:SetText(L.SECONDS:format(ns.db.interval)) end
    local function Change(delta)
        ns.db.interval = math.max(1, math.min(120, ns.db.interval + delta))
        Show()
    end
    local minus = CreateFrame("Button", nil, frame, "UIPanelButtonTemplate")
    minus:SetSize(24, 22)
    minus:SetPoint("LEFT")
    minus:SetText("-")
    minus:SetScript("OnClick", ns.Protect("options", function() Change(-1) end))
    local plus = CreateFrame("Button", nil, frame, "UIPanelButtonTemplate")
    plus:SetSize(24, 22)
    plus:SetPoint("RIGHT")
    plus:SetText("+")
    plus:SetScript("OnClick", ns.Protect("options", function() Change(1) end))
    Tooltip(minus, L.INTERVAL_TIP)
    Tooltip(plus, L.INTERVAL_TIP)
    refreshers[#refreshers + 1] = Show
end

function ns.BuildOptions()
    if panel then return end
    panel = CreateFrame("Frame")
    panel.name = "Sightseer"

    local title = panel:CreateFontString(nil, "ARTWORK", "GameFontNormalLarge")
    title:SetPoint("TOPLEFT", 16, -16)
    title:SetText("Sightseer")
    local subtitle = panel:CreateFontString(nil, "ARTWORK", "GameFontHighlightSmall")
    subtitle:SetPoint("TOPLEFT", title, "BOTTOMLEFT", 0, -8)
    subtitle:SetWidth(620)
    subtitle:SetJustifyH("LEFT")
    subtitle:SetText(L.OPTIONS_SUBTITLE)

    CheckBox(panel, "enabled", L.ENABLE, L.ENABLE_TIP, 16, -64)

    Heading(panel, L.HEADING_SHOTS, -104)
    CheckBox(panel, "places", L.PLACES, L.PLACES_TIP, 24, -124)
    CheckBox(panel, "friendly", L.FRIENDLY, L.FRIENDLY_TIP, 24, -152)
    CheckBox(panel, "hostile", L.HOSTILE, L.HOSTILE_TIP, 24, -180)
    CheckBox(panel, "hideInterface", L.HIDE_INTERFACE, L.HIDE_INTERFACE_TIP, 24, -208)
    CheckBox(panel, "combatShots", L.COMBAT_SHOTS, L.COMBAT_SHOTS_TIP, 24, -236)
    IntervalStepper(panel, -268)

    Heading(panel, L.HEADING_WORDS, -308)
    CheckBox(panel, "words", L.WORDS, L.WORDS_TIP, 24, -328)
    CheckBox(panel, "wordsShot", L.WORDS_SHOT, L.WORDS_SHOT_TIP, 24, -356)
    CheckBox(panel, "speech", L.SPEECH, L.SPEECH_TIP, 24, -384)

    Heading(panel, L.HEADING_PLAYERS, -424)
    CheckBox(panel, "allies", L.ALLIES, L.ALLIES_TIP, 24, -444)
    CheckBox(panel, "chats", L.CHATS, L.CHATS_TIP, 24, -472)

    local footer = panel:CreateFontString(nil, "ARTWORK", "GameFontHighlightSmall")
    footer:SetPoint("TOPLEFT", 16, -516)
    footer:SetWidth(620)
    footer:SetJustifyH("LEFT")
    refreshers[#refreshers + 1] = function() footer:SetText(ns.Summary() .. "\n\n" .. L.OPTIONS_FOOTER) end

    panel:SetScript("OnShow", function()
        for _, refresh in ipairs(refreshers) do refresh() end
    end)

    if Settings and Settings.RegisterCanvasLayoutCategory then
        local category = Settings.RegisterCanvasLayoutCategory(panel, panel.name)
        Settings.RegisterAddOnCategory(category)
        ns.settingsCategory = category
    elseif InterfaceOptions_AddCategory then
        InterfaceOptions_AddCategory(panel)
    end
end

function ns.OpenOptions()
    if ns.settingsCategory and Settings and Settings.OpenToCategory then
        Settings.OpenToCategory(ns.settingsCategory:GetID())
    elseif InterfaceOptionsFrame_OpenToCategory and panel then
        InterfaceOptionsFrame_OpenToCategory(panel)
        InterfaceOptionsFrame_OpenToCategory(panel)
    end
end
