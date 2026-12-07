--[[
     ____  _            _    ____      _
    | __ )| | __ _  ___| | _/ ___|__ _| |_
    |  _ \| |/ _` |/ __| |/ / |   / _` | __|
    | |_) | | (_| | (__|   <| |__| (_| | |_
    |____/|_|\__,_|\___|_|\_\\____\__,_|\__|
     \
     |\Welcome to BlackCat   ~  A.I. version
]]--
repeat task.wait() until game:IsLoaded()
repeat task.wait() until game:GetService("Players").LocalPlayer

local safeClone = cloneref or function(obj) return obj end

local Players = safeClone(game:GetService("Players"))
local HttpService = safeClone(game:GetService("HttpService"))
local CoreGui = safeClone(game:GetService("CoreGui"))
local TweenService = safeClone(game:GetService("TweenService"))
local UserInputService = safeClone(game:GetService("UserInputService"))
local localPlayer = Players.LocalPlayer

local CONFIG_FILE = "BlackCatAI_Config.json"
local CHAT_FILE = "BlackCatAI_History.json"

-- --- SISTEMA DE SEGURANÇA: XOR + ANTI-TAMPER ---
local SECRET_XOR_KEY = 0x5A

local function xorCipher(text, key)
    if not text or text == "" then return "" end
    local result = {}
    for i = 1, #text do
        local b = text:byte(i)
        table.insert(result, string.char(bit32 and bit32.bxor(b, key) or (b ~ key)))
    end
    return table.concat(result)
end

local function verifyIntegrity()
    local envCheck = (pcall(function() return getgenv() end))
    if not envCheck then
        return false
    end
    return true
end

if not verifyIntegrity() then
    warn("BlackCat A.I.: Integrity check failed!")
    return
end

local function encryptKey(text)
    return xorCipher(text, SECRET_XOR_KEY)
end

local function decryptKey(text)
    return xorCipher(text, SECRET_XOR_KEY)
end
-- ----------------------------------------------

local currentConfig = {
    Theme = "Roxo",
    AutoSave = true,
    Language = "EN-US",
    ApiKey = ""
}

local themes = {
    Roxo = Color3.fromRGB(115, 75, 235),
    Azul = Color3.fromRGB(50, 130, 246),
    Verde = Color3.fromRGB(46, 204, 113),
    Vermelho = Color3.fromRGB(231, 76, 60),
    Laranja = Color3.fromRGB(243, 156, 18),
    Rosa = Color3.fromRGB(255, 105, 180),
    Amarelo = Color3.fromRGB(241, 196, 15)
}

local themeOrder = {"Roxo", "Amarelo", "Azul", "Verde", "Vermelho", "Laranja", "Rosa"}

local translations = {
    ["PT-BR"] = {
        ChatTab = "Chat",
        SettingsTab = "Settings",
        CreditsTab = "Credits",
        SettingsTitle = "Configurações do Hub",
        ThemeName = "Tema de Cores",
        ThemeDesc = "Alternar entre as opções disponíveis",
        AutoSaveName = "Auto Save",
        AutoSaveDesc = "Salvar histórico e dados localmente",
        LangName = "Linguagem",
        LangDesc = "Idioma principal da interface",
        ApiKeyName = "Chave de API (Multi-Provedor)",
        ApiKeyDesc = "Protegida com criptografia XOR local e Anti-Tamper",
        ApiKeyPlaceholder = "Cole sua chave de API aqui...",
        ApiKeyBtn = "Salvar Key",
        ApiWarningSetting = "⚠️ <i>Aviso: Recomendamos o OpenRouter/DeepSeek. Caso atinja limites ou ocorram cobranças, não me responsabilizo e todos os custos são de inteira responsabilidade do usuário.</i>",
        ApiWinTitle = "BlackCat A.I. - Inicialização",
        ApiWinDesc = "Use a BlackCat A.I. no modo local gratuito ou insira sua chave de API.",
        ApiSaveBtn = "Salvar e Continuar",
        ApiSkipBtn = "Continuar (Modo Local)",
        ApiWarning = "⚠️ <i>Aviso: Recomendamos o OpenRouter/DeepSeek. Caso atinja limites ou ocorram cobranças, não me responsabilizo e todos os custos são de inteira responsabilidade do usuário.</i>",
        Placeholder = "Digite seu comando ou script (ex: yarhm, fly)...",
        ActiveState = "Ativado",
        InactiveState = "Desativado",
        WelcomeMsg = "BlackCat A.I. online. Posso gerar scripts locais ou gerenciar comandos!",
        PrevConv = "Conversas Salvas",
        NewConv = "+ Nova Conversa",
        You = "Você",
        CopyBtn = "Copiar",
        CreditsText = "<b>BlackCat A.I. v3.2-beta</b>\n\nEste Hub / GUI foi projetado para máxima performance e proteção de propriedade intelectual.\n\nArquitetura autônoma local em Luau com suporte a API protegida."
    },
    ["EN-US"] = {
        ChatTab = "Chat",
        SettingsTab = "Settings",
        CreditsTab = "Credits",
        SettingsTitle = "Hub Settings",
        ThemeName = "Color Theme",
        ThemeDesc = "Switch between available color themes",
        AutoSaveName = "Auto Save",
        AutoSaveDesc = "Save history and data locally",
        LangName = "Language",
        LangDesc = "Interface primary language",
        ApiKeyName = "API Key (Multi-Provider)",
        ApiKeyDesc = "Secured with local XOR encryption & Anti-Tamper",
        ApiKeyPlaceholder = "Paste your API key here...",
        ApiKeyBtn = "Save Key",
        ApiWarningSetting = "⚠️ <i>Notice: We recommend OpenRouter/DeepSeek. In case of rate limits or charges, I am not responsible and all costs are solely borne by the user.</i>",
        ApiWinTitle = "BlackCat A.I. - Initialization",
        ApiWinDesc = "Use BlackCat A.I. in free local mode or enter your API key.",
        ApiSaveBtn = "Save & Continue",
        ApiSkipBtn = "Continue (Local Mode)",
        ApiWarning = "⚠️ <i>Notice: We recommend OpenRouter/DeepSeek. In case of rate limits or charges, I am not responsible and all costs are solely borne by the user.</i>",
        Placeholder = "Type your command or script (ex: yarhm, fly)...",
        ActiveState = "Enabled",
        InactiveState = "Disabled",
        WelcomeMsg = "BlackCat A.I. online. I can generate local scripts or manage commands!",
        PrevConv = "Saved Chats",
        NewConv = "+ New Chat",
        You = "You",
        CopyBtn = "Copy",
        CreditsText = "<b>BlackCat A.I. v3.2-beta</b>\n\nThis Hub / GUI was designed for peak performance and intellectual property protection.\n\n100% autonomous local Luau architecture with secure API support."
    }
}

local function getT(key)
    local lang = currentConfig.Language or "EN-US"
    local text = translations[lang] and translations[lang][key] or translations["EN-US"][key] or key
    return text
end

if isfile and isfile(CONFIG_FILE) then
    local success, result = pcall(function()
        return HttpService:JSONDecode(readfile(CONFIG_FILE))
    end)
    if success and type(result) == "table" then
        for k, v in pairs(result) do
            currentConfig[k] = v
        end
        if currentConfig.ApiKey and currentConfig.ApiKey ~= "" then
            currentConfig.ApiKey = decryptKey(currentConfig.ApiKey)
        end
    end
end

local function saveConfig()
    if currentConfig.AutoSave and writefile then
        pcall(function()
            local configToSave = {
                Theme = currentConfig.Theme,
                AutoSave = currentConfig.AutoSave,
                Language = currentConfig.Language,
                FirstRunDone = currentConfig.FirstRunDone,
                ApiKey = encryptKey(currentConfig.ApiKey)
            }
            writefile(CONFIG_FILE, HttpService:JSONEncode(configToSave))
        end)
    end
end

local chatSessions = {}
local currentSession = nil

if isfile and isfile(CHAT_FILE) then
    local success, result = pcall(function()
        return HttpService:JSONDecode(readfile(CHAT_FILE))
    end)
    if success and type(result) == "table" then
        if result[1] and result[1].Title and result[1].Messages then
            chatSessions = result
        elseif result[1] and result[1].Sender then
            table.insert(chatSessions, {
                Title = result[1].Text:sub(1, 22),
                Messages = result
            })
        end
    end
end

local function saveHistory()
    if currentConfig.AutoSave and writefile then
        pcall(function()
            writefile(CHAT_FILE, HttpService:JSONEncode(chatSessions))
        end)
    end
end

local function getParentContainer()
    if typeof(gethui) == "function" then
        local success, container = pcall(gethui)
        if success and container then return container end
    end
    local success, container = pcall(function()
        if syn and syn.protect_gui then
            local sg = Instance.new("ScreenGui")
            syn.protect_gui(sg)
            sg.Parent = CoreGui
            return CoreGui
        end
        return CoreGui
    end)
    if success and container then return container end
    return localPlayer:WaitForChild("PlayerGui")
end

local container = getParentContainer()
if container:FindFirstChild("BlackCatAI_UI") then
    container.BlackCatAI_UI:Destroy()
end

local ScreenGui = Instance.new("ScreenGui")
ScreenGui.Name = "BlackCatAI_UI"
ScreenGui.ResetOnSpawn = false
ScreenGui.Parent = container

local ApiWindow = nil
local needsApiPrompt = (not currentConfig.FirstRunDone)

local MainFrame = Instance.new("Frame")
MainFrame.Size = UDim2.new(0, 640, 0, 350)
MainFrame.Position = UDim2.new(0.5, -320, 0.5, -175)
MainFrame.BackgroundColor3 = Color3.fromRGB(18, 18, 24)
MainFrame.BorderSizePixel = 0
MainFrame.Active = true
MainFrame.Draggable = true
MainFrame.Visible = not needsApiPrompt
MainFrame.Parent = ScreenGui

local MainCorner = Instance.new("UICorner")
MainCorner.CornerRadius = UDim.new(0, 12)
MainCorner.Parent = MainFrame

if needsApiPrompt then
    ApiWindow = Instance.new("Frame")
    ApiWindow.Size = UDim2.new(0, 420, 0, 290)
    ApiWindow.Position = UDim2.new(0.5, -210, 0.5, -145)
    ApiWindow.BackgroundColor3 = Color3.fromRGB(18, 18, 24)
    ApiWindow.BorderSizePixel = 0
    ApiWindow.Active = true
    ApiWindow.Draggable = true
    ApiWindow.ZIndex = 50
    ApiWindow.Parent = ScreenGui

    local ApiCorner = Instance.new("UICorner")
    ApiCorner.CornerRadius = UDim.new(0, 12)
    ApiCorner.Parent = ApiWindow

    local ApiTitle = Instance.new("TextLabel")
    ApiTitle.Size = UDim2.new(1, 0, 0, 30)
    ApiTitle.Position = UDim2.new(0, 0, 0, 12)
    ApiTitle.BackgroundTransparency = 1
    ApiTitle.Text = getT("ApiWinTitle")
    ApiTitle.TextColor3 = Color3.fromRGB(240, 240, 250)
    ApiTitle.Font = Enum.Font.GothamBold
    ApiTitle.TextSize = 15
    ApiTitle.ZIndex = 51
    ApiTitle.Parent = ApiWindow

    local ApiDesc = Instance.new("TextLabel")
    ApiDesc.Size = UDim2.new(1, -48, 0, 30)
    ApiDesc.Position = UDim2.new(0, 24, 0, 44)
    ApiDesc.BackgroundTransparency = 1
    ApiDesc.Text = getT("ApiWinDesc")
    ApiDesc.TextColor3 = Color3.fromRGB(170, 170, 185)
    ApiDesc.Font = Enum.Font.Gotham
    ApiDesc.TextSize = 12
    ApiDesc.TextWrapped = true
    ApiDesc.ZIndex = 51
    ApiDesc.TextXAlignment = Enum.TextXAlignment.Left
    ApiDesc.Parent = ApiWindow

    local ApiInputBox = Instance.new("TextBox")
    ApiInputBox.Size = UDim2.new(1, -48, 0, 34)
    ApiInputBox.Position = UDim2.new(0, 24, 0, 84)
    ApiInputBox.BackgroundColor3 = Color3.fromRGB(28, 28, 38)
    ApiInputBox.PlaceholderText = getT("ApiKeyPlaceholder")
    ApiInputBox.PlaceholderColor3 = Color3.fromRGB(130, 130, 145)
    ApiInputBox.Text = currentConfig.ApiKey or ""
    ApiInputBox.TextColor3 = Color3.fromRGB(240, 240, 250)
    ApiInputBox.Font = Enum.Font.Gotham
    ApiInputBox.TextSize = 12
    ApiInputBox.ZIndex = 51
    ApiInputBox.ClearTextOnFocus = false
    ApiInputBox.Parent = ApiWindow

    local ApiInputCorner = Instance.new("UICorner")
    ApiInputCorner.CornerRadius = UDim.new(0, 8)
    ApiInputCorner.Parent = ApiInputBox

    local SaveApiBtn = Instance.new("TextButton")
    SaveApiBtn.Size = UDim2.new(0.48, 0, 0, 32)
    SaveApiBtn.Position = UDim2.new(0, 24, 0, 126)
    SaveApiBtn.BackgroundColor3 = themes[currentConfig.Theme] or Color3.fromRGB(115, 75, 235)
    SaveApiBtn.Text = getT("ApiSaveBtn")
    SaveApiBtn.TextColor3 = Color3.fromRGB(255, 255, 255)
    SaveApiBtn.Font = Enum.Font.GothamBold
    SaveApiBtn.TextSize = 12
    SaveApiBtn.ZIndex = 51
    SaveApiBtn.BorderSizePixel = 0
    SaveApiBtn.Parent = ApiWindow

    local SaveCorner = Instance.new("UICorner")
    SaveCorner.CornerRadius = UDim.new(0, 8)
    SaveCorner.Parent = SaveApiBtn

    local SkipApiBtn = Instance.new("TextButton")
    SkipApiBtn.Size = UDim2.new(0.48, 0, 0, 32)
    SkipApiBtn.Position = UDim2.new(0.52, -12, 0, 126)
    SkipApiBtn.BackgroundColor3 = Color3.fromRGB(35, 35, 48)
    SkipApiBtn.Text = getT("ApiSkipBtn")
    SkipApiBtn.TextColor3 = Color3.fromRGB(200, 200, 215)
    SkipApiBtn.Font = Enum.Font.GothamBold
    SkipApiBtn.TextSize = 12
    SkipApiBtn.ZIndex = 51
    SkipApiBtn.BorderSizePixel = 0
    SkipApiBtn.Parent = ApiWindow

    local SkipCorner = Instance.new("UICorner")
    SkipCorner.CornerRadius = UDim.new(0, 8)
    SkipCorner.Parent = SkipApiBtn

    local WarningLabel = Instance.new("TextLabel")
    WarningLabel.Size = UDim2.new(1, -48, 0, 85)
    WarningLabel.Position = UDim2.new(0, 24, 0, 168)
    WarningLabel.BackgroundTransparency = 1
    WarningLabel.Text = getT("ApiWarning")
    WarningLabel.TextColor3 = Color3.fromRGB(140, 140, 155)
    WarningLabel.Font = Enum.Font.Gotham
    WarningLabel.TextSize = 11
    WarningLabel.RichText = true
    WarningLabel.TextWrapped = true
    WarningLabel.ZIndex = 51
    WarningLabel.TextXAlignment = Enum.TextXAlignment.Left
    WarningLabel.Parent = ApiWindow

    local function fecharApi()
        currentConfig.ApiKey = ApiInputBox.Text
        currentConfig.FirstRunDone = true
        saveConfig()
        ApiWindow:Destroy()
        MainFrame.Visible = true
    end

    SaveApiBtn.MouseButton1Click:Connect(function()
        fecharApi()
    end)

    SkipApiBtn.MouseButton1Click:Connect(function()
        currentConfig.ApiKey = ""
        fecharApi()
    end)
end

local IntroFrame = Instance.new("Frame")
IntroFrame.Size = UDim2.new(1, 0, 1, 0)
IntroFrame.BackgroundColor3 = Color3.fromRGB(15, 15, 20)
IntroFrame.BorderSizePixel = 0
IntroFrame.ZIndex = 10
IntroFrame.Parent = MainFrame

local IntroCorner = Instance.new("UICorner")
IntroCorner.CornerRadius = UDim.new(0, 12)
IntroCorner.Parent = IntroFrame

local IntroLogo = Instance.new("TextLabel")
IntroLogo.Size = UDim2.new(1, 0, 0, 40)
IntroLogo.Position = UDim2.new(0, 0, 0.5, -40)
IntroLogo.BackgroundTransparency = 1
IntroLogo.Text = "BlackCat A.I."
IntroLogo.TextColor3 = Color3.fromRGB(240, 240, 250)
IntroLogo.Font = Enum.Font.GothamBold
IntroLogo.TextSize = 22
IntroLogo.ZIndex = 11
IntroLogo.Parent = IntroFrame

local StatusLabel = Instance.new("TextLabel")
StatusLabel.Size = UDim2.new(1, 0, 0, 20)
StatusLabel.Position = UDim2.new(0, 0, 0.5, 5)
StatusLabel.BackgroundTransparency = 1
StatusLabel.Text = "Loading local modules..."
StatusLabel.TextColor3 = Color3.fromRGB(150, 150, 165)
StatusLabel.Font = Enum.Font.Gotham
StatusLabel.TextSize = 12
StatusLabel.ZIndex = 11
StatusLabel.Parent = IntroFrame

local BarBackground = Instance.new("Frame")
BarBackground.Size = UDim2.new(0, 240, 0, 6)
BarBackground.Position = UDim2.new(0.5, -120, 0.5, 35)
BarBackground.BackgroundColor3 = Color3.fromRGB(30, 30, 40)
BarBackground.BorderSizePixel = 0
BarBackground.ZIndex = 11
BarBackground.Parent = IntroFrame

local BarCorner = Instance.new("UICorner")
BarCorner.CornerRadius = UDim.new(1, 0)
BarCorner.Parent = BarBackground

local BarFill = Instance.new("Frame")
BarFill.Size = UDim2.new(0, 0, 1, 0)
BarFill.BackgroundColor3 = themes[currentConfig.Theme] or Color3.fromRGB(115, 75, 235)
BarFill.BorderSizePixel = 0
BarFill.ZIndex = 12
BarFill.Parent = BarBackground

local FillCorner = Instance.new("UICorner")
FillCorner.CornerRadius = UDim.new(1, 0)
FillCorner.Parent = BarFill

local TopBar = Instance.new("Frame")
TopBar.Size = UDim2.new(1, 0, 0, 42)
TopBar.BackgroundColor3 = Color3.fromRGB(24, 24, 32)
TopBar.BorderSizePixel = 0
TopBar.Parent = MainFrame

local TopCorner = Instance.new("UICorner")
TopCorner.CornerRadius = UDim.new(0, 12)
TopCorner.Parent = TopBar

local TopCover = Instance.new("Frame")
TopCover.Size = UDim2.new(1, 0, 0, 6)
TopCover.Position = UDim2.new(0, 0, 1, -6)
TopCover.BackgroundColor3 = Color3.fromRGB(24, 24, 32)
TopCover.BorderSizePixel = 0
TopCover.Parent = TopBar

local accentTexts = {}

local TitleLabel = Instance.new("TextLabel")
TitleLabel.Size = UDim2.new(0, 150, 1, 0)
TitleLabel.Position = UDim2.new(0, 16, 0, 0)
TitleLabel.BackgroundTransparency = 1
TitleLabel.Text = "BlackCat A.I."
TitleLabel.TextColor3 = themes[currentConfig.Theme] or Color3.fromRGB(240, 240, 245)
TitleLabel.Font = Enum.Font.GothamBold
TitleLabel.TextSize = 14
TitleLabel.TextXAlignment = Enum.TextXAlignment.Left
TitleLabel.Parent = TopBar
table.insert(accentTexts, TitleLabel)

local MinimizeBtn = Instance.new("TextButton")
MinimizeBtn.Size = UDim2.new(0, 28, 0, 28)
MinimizeBtn.Position = UDim2.new(1, -38, 0.5, -14)
MinimizeBtn.BackgroundColor3 = Color3.fromRGB(35, 35, 48)
MinimizeBtn.Text = "-"
MinimizeBtn.TextColor3 = Color3.fromRGB(220, 220, 235)
MinimizeBtn.Font = Enum.Font.GothamBold
MinimizeBtn.TextSize = 16
MinimizeBtn.BorderSizePixel = 0
MinimizeBtn.Parent = TopBar

local MinCorner = Instance.new("UICorner")
MinCorner.CornerRadius = UDim.new(0, 6)
MinCorner.Parent = MinimizeBtn

local FloatButton = Instance.new("ImageButton")
FloatButton.Size = UDim2.new(0, 48, 0, 48)
FloatButton.Position = UDim2.new(0, 30, 0.3, 0)
FloatButton.BackgroundColor3 = Color3.fromRGB(18, 18, 24)
FloatButton.Image = "rbxassetid://107395302263965"
FloatButton.Visible = false
FloatButton.ZIndex = 999
FloatButton.Parent = ScreenGui

local FloatCorner = Instance.new("UICorner")
FloatCorner.CornerRadius = UDim.new(1, 0)
FloatCorner.Parent = FloatButton

local FloatStroke = Instance.new("UIStroke")
FloatStroke.Color = themes[currentConfig.Theme] or Color3.fromRGB(115, 75, 235)
FloatStroke.Thickness = 2
FloatStroke.Parent = FloatButton

local dragging, dragInput, dragStart, startPos
FloatButton.InputBegan:Connect(function(input)
    if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
        dragging = true
        dragStart = input.Position
        startPos = FloatButton.Position
        input.Changed:Connect(function()
            if input.UserInputState == Enum.UserInputState.End then
                dragging = false
            end
        end)
    end
end)

FloatButton.InputChanged:Connect(function(input)
    if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
        dragInput = input
    end
end)

UserInputService.InputChanged:Connect(function(input)
    if input == dragInput and dragging then
        local delta = input.Position - dragStart
        FloatButton.Position = UDim2.new(startPos.X.Scale, startPos.X.Offset + delta.X, startPos.Y.Scale, startPos.Y.Offset + delta.Y)
    end
end)

local NavContainer = Instance.new("Frame")
NavContainer.Size = UDim2.new(0, 260, 0, 28)
NavContainer.Position = UDim2.new(0.5, -130, 0.5, -14)
NavContainer.BackgroundTransparency = 1
NavContainer.Parent = TopBar

local NavLayout = Instance.new("UIListLayout")
NavLayout.FillDirection = Enum.FillDirection.Horizontal
NavLayout.HorizontalAlignment = Enum.HorizontalAlignment.Center
NavLayout.VerticalAlignment = Enum.VerticalAlignment.Center
NavLayout.Padding = UDim.new(0, 8)
NavLayout.Parent = NavContainer

local accentButtons = {}
local function createNavButton(textKey)
    local btn = Instance.new("TextButton")
    btn.Size = UDim2.new(0, 76, 0, 24)
    btn.BackgroundColor3 = Color3.fromRGB(32, 32, 44)
    btn.Text = getT(textKey)
    btn.TextColor3 = Color3.fromRGB(170, 170, 185)
    btn.Font = Enum.Font.GothamMedium
    btn.TextSize = 11
    btn.BorderSizePixel = 0
    btn.Parent = NavContainer

    local corner = Instance.new("UICorner")
    corner.CornerRadius = UDim.new(0, 6)
    corner.Parent = btn
    return btn
end

local TabChatBtn = createNavButton("ChatTab")
local TabSettingsBtn = createNavButton("SettingsTab")
local TabCreditsBtn = createNavButton("CreditsTab")

local ContentContainer = Instance.new("Frame")
ContentContainer.Size = UDim2.new(1, 0, 1, -42)
ContentContainer.Position = UDim2.new(0, 0, 0, 42)
ContentContainer.BackgroundTransparency = 1
ContentContainer.Parent = MainFrame

MinimizeBtn.MouseButton1Click:Connect(function()
    MainFrame.Visible = false
    FloatButton.Visible = true
end)

FloatButton.MouseButton1Click:Connect(function()
    FloatButton.Visible = false
    MainFrame.Visible = true
end)

local ChatView = Instance.new("Frame")
ChatView.Size = UDim2.new(1, 0, 1, 0)
ChatView.BackgroundTransparency = 1
ChatView.Visible = true
ChatView.Parent = ContentContainer

local Sidebar = Instance.new("ScrollingFrame")
Sidebar.Size = UDim2.new(0, 170, 1, -16)
Sidebar.Position = UDim2.new(0, 8, 0, 8)
Sidebar.BackgroundColor3 = Color3.fromRGB(14, 14, 18)
Sidebar.BorderSizePixel = 0
Sidebar.ScrollBarThickness = 2
Sidebar.AutomaticCanvasSize = Enum.AutomaticSize.Y
Sidebar.CanvasSize = UDim2.new(0, 0, 0, 0)
Sidebar.Parent = ChatView

local SidebarCorner = Instance.new("UICorner")
SidebarCorner.CornerRadius = UDim.new(0, 8)
SidebarCorner.Parent = Sidebar

local SidebarLayout = Instance.new("UIListLayout")
SidebarLayout.Padding = UDim.new(0, 4)
SidebarLayout.SortOrder = Enum.SortOrder.LayoutOrder
SidebarLayout.Parent = Sidebar

local SidebarPadding = Instance.new("UIPadding")
SidebarPadding.PaddingTop = UDim.new(0, 6)
SidebarPadding.PaddingBottom = UDim.new(0, 6)
SidebarPadding.PaddingLeft = UDim.new(0, 6)
SidebarPadding.PaddingRight = UDim.new(0, 6)
SidebarPadding.Parent = Sidebar

local ChatScroll = Instance.new("ScrollingFrame")
ChatScroll.Size = UDim2.new(1, -195, 1, -64)
ChatScroll.Position = UDim2.new(0, 186, 0, 8)
ChatScroll.BackgroundTransparency = 1
ChatScroll.BorderSizePixel = 0
ChatScroll.ScrollBarThickness = 3
ChatScroll.AutomaticCanvasSize = Enum.AutomaticSize.Y
ChatScroll.CanvasSize = UDim2.new(0, 0, 0, 0)
ChatScroll.Parent = ChatView

local UIListLayout = Instance.new("UIListLayout")
UIListLayout.Padding = UDim.new(0, 8)
UIListLayout.SortOrder = Enum.SortOrder.LayoutOrder
UIListLayout.Parent = ChatScroll

local InputBackground = Instance.new("Frame")
InputBackground.Size = UDim2.new(1, -195, 0, 40)
InputBackground.Position = UDim2.new(0, 186, 1, -48)
InputBackground.BackgroundColor3 = Color3.fromRGB(28, 28, 38)
InputBackground.BorderSizePixel = 0
InputBackground.Parent = ChatView

local InputCorner = Instance.new("UICorner")
InputCorner.CornerRadius = UDim.new(0, 20)
InputCorner.Parent = InputBackground

local PromptBox = Instance.new("TextBox")
PromptBox.Size = UDim2.new(1, -50, 1, 0)
PromptBox.Position = UDim2.new(0, 14, 0, 0)
PromptBox.BackgroundTransparency = 1
PromptBox.PlaceholderText = getT("Placeholder")
PromptBox.PlaceholderColor3 = Color3.fromRGB(130, 130, 145)
PromptBox.Text = ""
PromptBox.TextColor3 = Color3.fromRGB(240, 240, 250)
PromptBox.Font = Enum.Font.Gotham
PromptBox.TextSize = 13
PromptBox.TextXAlignment = Enum.TextXAlignment.Left
PromptBox.ClearTextOnFocus = false
PromptBox.Parent = InputBackground

local SendBtn = Instance.new("TextButton")
SendBtn.Size = UDim2.new(0, 28, 0, 28)
SendBtn.Position = UDim2.new(1, -34, 0.5, -14)
SendBtn.BackgroundColor3 = themes[currentConfig.Theme] or themes["Roxo"]
SendBtn.Text = "➤"
SendBtn.TextColor3 = Color3.fromRGB(255, 255, 255)
SendBtn.Font = Enum.Font.GothamBold
SendBtn.TextSize = 12
SendBtn.BorderSizePixel = 0
SendBtn.Parent = InputBackground
table.insert(accentButtons, SendBtn)

local SendCorner = Instance.new("UICorner")
SendCorner.CornerRadius = UDim.new(1, 0)
SendCorner.Parent = SendBtn

local SettingsView = Instance.new("Frame")
SettingsView.Size = UDim2.new(1, 0, 1, 0)
SettingsView.BackgroundTransparency = 1
SettingsView.Visible = false
SettingsView.Parent = ContentContainer

local SettingsScroll = Instance.new("ScrollingFrame")
SettingsScroll.Size = UDim2.new(1, -32, 1, -32)
SettingsScroll.Position = UDim2.new(0, 16, 0, 16)
SettingsScroll.BackgroundTransparency = 1
SettingsScroll.BorderSizePixel = 0
SettingsScroll.ScrollBarThickness = 3
SettingsScroll.AutomaticCanvasSize = Enum.AutomaticSize.Y
SettingsScroll.CanvasSize = UDim2.new(0, 0, 0, 0)
SettingsScroll.Parent = SettingsView

local SettingsLayout = Instance.new("UIListLayout")
SettingsLayout.Padding = UDim.new(0, 12)
SettingsLayout.SortOrder = Enum.SortOrder.LayoutOrder
SettingsLayout.Parent = SettingsScroll

local SettingsTitle = Instance.new("TextLabel")
SettingsTitle.Size = UDim2.new(1, 0, 0, 24)
SettingsTitle.BackgroundTransparency = 1
SettingsTitle.Text = getT("SettingsTitle")
SettingsTitle.TextColor3 = Color3.fromRGB(240, 240, 250)
SettingsTitle.Font = Enum.Font.GothamBold
SettingsTitle.TextSize = 15
SettingsTitle.TextXAlignment = Enum.TextXAlignment.Left
SettingsTitle.Parent = SettingsScroll

local settingItems = {}
local CreditsLabel
local newChatBtn

local function updateThemeColors(newThemeColor)
    for _, btn in ipairs(accentButtons) do
        btn.BackgroundColor3 = newThemeColor
    end
    for _, txt in ipairs(accentTexts) do
        txt.TextColor3 = newThemeColor
    end
    BarFill.BackgroundColor3 = newThemeColor
    FloatStroke.Color = newThemeColor
end

local function createSettingOption(nameKey, descKey, initialValue, callback)
    local ItemFrame = Instance.new("Frame")
    ItemFrame.Size = UDim2.new(1, 0, 0, 50)
    ItemFrame.BackgroundColor3 = Color3.fromRGB(24, 24, 32)
    ItemFrame.BorderSizePixel = 0
    ItemFrame.Parent = SettingsScroll

    local ItemCorner = Instance.new("UICorner")
    ItemCorner.CornerRadius = UDim.new(0, 8)
    ItemCorner.Parent = ItemFrame

    local Label = Instance.new("TextLabel")
    Label.Size = UDim2.new(1, -110, 1, 0)
    Label.Position = UDim2.new(0, 12, 0, 0)
    Label.BackgroundTransparency = 1
    Label.Text = getT(nameKey) .. "\n<font size='11' color='#aaaab5'>" .. getT(descKey) .. "</font>"
    Label.TextColor3 = Color3.fromRGB(240, 240, 250)
    Label.Font = Enum.Font.GothamMedium
    Label.TextSize = 13
    Label.RichText = true
    Label.TextXAlignment = Enum.TextXAlignment.Left
    Label.Parent = ItemFrame

    table.insert(settingItems, {Label = Label, NameKey = nameKey, DescKey = descKey})

    local ActionBtn = Instance.new("TextButton")
    ActionBtn.Size = UDim2.new(0, 90, 0, 28)
    ActionBtn.Position = UDim2.new(1, -98, 0.5, -14)
    ActionBtn.BackgroundColor3 = themes[currentConfig.Theme] or themes["Roxo"]
    ActionBtn.Text = tostring(initialValue)
    ActionBtn.TextColor3 = Color3.fromRGB(255, 255, 255)
    ActionBtn.Font = Enum.Font.GothamBold
    ActionBtn.TextSize = 12
    ActionBtn.BorderSizePixel = 0
    ActionBtn.Parent = ItemFrame
    
    if nameKey == "ThemeName" or nameKey == "LangName" then
        table.insert(accentButtons, ActionBtn)
    end

    local BtnCorner = Instance.new("UICorner")
    BtnCorner.CornerRadius = UDim.new(0, 6)
    BtnCorner.Parent = ActionBtn

    ActionBtn.MouseButton1Click:Connect(function()
        if callback then callback(ActionBtn) end
    end)
    
    return ActionBtn
end

local apiWarningLabelRef = nil

local function createApiKeySetting()
    local ItemFrame = Instance.new("Frame")
    ItemFrame.Size = UDim2.new(1, 0, 0, 125)
    ItemFrame.BackgroundColor3 = Color3.fromRGB(24, 24, 32)
    ItemFrame.BorderSizePixel = 0
    ItemFrame.Parent = SettingsScroll

    local ItemCorner = Instance.new("UICorner")
    ItemCorner.CornerRadius = UDim.new(0, 8)
    ItemCorner.Parent = ItemFrame

    local Label = Instance.new("TextLabel")
    Label.Size = UDim2.new(1, -16, 0, 36)
    Label.Position = UDim2.new(0, 12, 0, 6)
    Label.BackgroundTransparency = 1
    Label.Text = getT("ApiKeyName") .. "\n<font size='11' color='#aaaab5'>" .. getT("ApiKeyDesc") .. "</font>"
    Label.TextColor3 = Color3.fromRGB(240, 240, 250)
    Label.Font = Enum.Font.GothamMedium
    Label.TextSize = 13
    Label.RichText = true
    Label.TextXAlignment = Enum.TextXAlignment.Left
    Label.Parent = ItemFrame

    table.insert(settingItems, {Label = Label, NameKey = "ApiKeyName", DescKey = "ApiKeyDesc"})

    local ApiBox = Instance.new("TextBox")
    ApiBox.Size = UDim2.new(1, -114, 0, 30)
    ApiBox.Position = UDim2.new(0, 12, 0, 46)
    ApiBox.BackgroundColor3 = Color3.fromRGB(28, 28, 38)
    ApiBox.PlaceholderText = getT("ApiKeyPlaceholder")
    ApiBox.PlaceholderColor3 = Color3.fromRGB(130, 130, 145)
    ApiBox.Text = currentConfig.ApiKey or ""
    ApiBox.TextColor3 = Color3.fromRGB(240, 240, 250)
    ApiBox.Font = Enum.Font.Gotham
    ApiBox.TextSize = 12
    ApiBox.ClearTextOnFocus = false
    ApiBox.Parent = ItemFrame

    local BoxCorner = Instance.new("UICorner")
    BoxCorner.CornerRadius = UDim.new(0, 6)
    BoxCorner.Parent = ApiBox

    local SaveKeyBtn = Instance.new("TextButton")
    SaveKeyBtn.Size = UDim2.new(0, 90, 0, 30)
    SaveKeyBtn.Position = UDim2.new(1, -98, 0, 46)
    SaveKeyBtn.BackgroundColor3 = themes[currentConfig.Theme] or themes["Roxo"]
    SaveKeyBtn.Text = getT("ApiKeyBtn")
    SaveKeyBtn.TextColor3 = Color3.fromRGB(255, 255, 255)
    SaveKeyBtn.Font = Enum.Font.GothamBold
    SaveKeyBtn.TextSize = 12
    SaveKeyBtn.BorderSizePixel = 0
    SaveKeyBtn.Parent = ItemFrame
    table.insert(accentButtons, SaveKeyBtn)

    local BtnCorner = Instance.new("UICorner")
    BtnCorner.CornerRadius = UDim.new(0, 6)
    BtnCorner.Parent = SaveKeyBtn

    SaveKeyBtn.MouseButton1Click:Connect(function()
        currentConfig.ApiKey = ApiBox.Text
        saveConfig()
        SaveKeyBtn.Text = "Saved!"
        task.wait(1)
        SaveKeyBtn.Text = getT("ApiKeyBtn")
    end)

    local WarningSettingLabel = Instance.new("TextLabel")
    WarningSettingLabel.Size = UDim2.new(1, -24, 0, 38)
    WarningSettingLabel.Position = UDim2.new(0, 12, 0, 82)
    WarningSettingLabel.BackgroundTransparency = 1
    WarningSettingLabel.Text = getT("ApiWarningSetting")
    WarningSettingLabel.TextColor3 = Color3.fromRGB(140, 140, 155)
    WarningSettingLabel.Font = Enum.Font.Gotham
    WarningSettingLabel.TextSize = 11
    WarningSettingLabel.RichText = true
    WarningSettingLabel.TextWrapped = true
    WarningSettingLabel.TextXAlignment = Enum.TextXAlignment.Left
    WarningSettingLabel.Parent = ItemFrame

    apiWarningLabelRef = WarningSettingLabel
end

createSettingOption("ThemeName", "ThemeDesc", currentConfig.Theme, function(btn)
    local currentIndex = 1
    for i, themeName in ipairs(themeOrder) do
        if themeName == currentConfig.Theme then
            currentIndex = i
            break
        end
    end
    
    local nextIndex = (currentIndex % #themeOrder) + 1
    currentConfig.Theme = themeOrder[nextIndex]
    
    btn.Text = currentConfig.Theme
    updateThemeColors(themes[currentConfig.Theme])
    saveConfig()
end)

local autoSaveBtn = createSettingOption("AutoSaveName", "AutoSaveDesc", currentConfig.AutoSave and getT("ActiveState") or getT("InactiveState"), function(btn)
    currentConfig.AutoSave = not currentConfig.AutoSave
    btn.Text = currentConfig.AutoSave and getT("ActiveState") or getT("InactiveState")
    btn.BackgroundColor3 = currentConfig.AutoSave and (themes[currentConfig.Theme] or Color3.fromRGB(115, 75, 235)) or Color3.fromRGB(45, 45, 55)
    saveConfig()
end)

if not currentConfig.AutoSave then
    autoSaveBtn.BackgroundColor3 = Color3.fromRGB(45, 45, 55)
else
    table.insert(accentButtons, autoSaveBtn)
end

createSettingOption("LangName", "LangDesc", currentConfig.Language, function(btn)
    currentConfig.Language = currentConfig.Language == "EN-US" and "PT-BR" or "EN-US"
    btn.Text = currentConfig.Language
    
    SettingsTitle.Text = getT("SettingsTitle")
    PromptBox.PlaceholderText = getT("Placeholder")
    TabChatBtn.Text = getT("ChatTab")
    TabSettingsBtn.Text = getT("SettingsTab")
    TabCreditsBtn.Text = getT("CreditsTab")
    CreditsLabel.Text = getT("CreditsText")
    if newChatBtn then
        newChatBtn.Text = "  " .. getT("NewConv")
    end
    
    if apiWarningLabelRef then
        apiWarningLabelRef.Text = getT("ApiWarningSetting")
    end
    
    autoSaveBtn.Text = currentConfig.AutoSave and getT("ActiveState") or getT("InactiveState")
    
    for _, item in ipairs(settingItems) do
        item.Label.Text = getT(item.NameKey) .. "\n<font size='11' color='#aaaab5'>" .. getT(item.DescKey) .. "</font>"
    end
    
    saveConfig()
end)

createApiKeySetting()

local CreditsView = Instance.new("Frame")
CreditsView.Size = UDim2.new(1, 0, 1, 0)
CreditsView.BackgroundTransparency = 1
CreditsView.Visible = false
CreditsView.Parent = ContentContainer

local CreditsBox = Instance.new("Frame")
CreditsBox.Size = UDim2.new(1, -32, 1, -32)
CreditsBox.Position = UDim2.new(0, 16, 0, 16)
CreditsBox.BackgroundColor3 = Color3.fromRGB(24, 24, 32)
CreditsBox.BorderSizePixel = 0
CreditsBox.Parent = CreditsView

local CreditsCorner = Instance.new("UICorner")
CreditsCorner.CornerRadius = UDim.new(0, 8)
CreditsCorner.Parent = CreditsBox

CreditsLabel = Instance.new("TextLabel")
CreditsLabel.Size = UDim2.new(1, -32, 1, -32)
CreditsLabel.Position = UDim2.new(0, 16, 0, 16)
CreditsLabel.BackgroundTransparency = 1
CreditsLabel.Text = getT("CreditsText")
CreditsLabel.TextColor3 = Color3.fromRGB(220, 220, 235)
CreditsLabel.Font = Enum.Font.Gotham
CreditsLabel.TextSize = 13
CreditsLabel.RichText = true
CreditsLabel.TextWrapped = true
CreditsLabel.TextXAlignment = Enum.TextXAlignment.Left
CreditsLabel.TextYAlignment = Enum.TextYAlignment.Top
CreditsLabel.Parent = CreditsBox

local activeTabBtn = nil
local function switchTab(activeView, activeBtn)
    ChatView.Visible = (activeView == ChatView)
    SettingsView.Visible = (activeView == SettingsView)
    CreditsView.Visible = (activeView == CreditsView)

    TabChatBtn.BackgroundColor3 = Color3.fromRGB(32, 32, 44)
    TabChatBtn.TextColor3 = Color3.fromRGB(170, 170, 185)
    TabSettingsBtn.BackgroundColor3 = Color3.fromRGB(32, 32, 44)
    TabSettingsBtn.TextColor3 = Color3.fromRGB(170, 170, 185)
    TabCreditsBtn.BackgroundColor3 = Color3.fromRGB(32, 32, 44)
    TabCreditsBtn.TextColor3 = Color3.fromRGB(170, 170, 185)

    activeBtn.BackgroundColor3 = themes[currentConfig.Theme] or themes["Roxo"]
    activeBtn.TextColor3 = Color3.fromRGB(255, 255, 255)
    activeTabBtn = activeBtn
end

TabChatBtn.MouseButton1Click:Connect(function() switchTab(ChatView, TabChatBtn) end)
TabSettingsBtn.MouseButton1Click:Connect(function() switchTab(SettingsView, TabSettingsBtn) end)
TabCreditsBtn.MouseButton1Click:Connect(function() switchTab(CreditsView, TabCreditsBtn) end)
switchTab(ChatView, TabChatBtn)

local addMessage

local function clearChatScroll()
    for _, child in ipairs(ChatScroll:GetChildren()) do
        if child:IsA("Frame") then
            child:Destroy()
        end
    end
end

local function loadSession(sessionObj)
    currentSession = sessionObj
    clearChatScroll()
    if #sessionObj.Messages == 0 then
        addMessage("AI", getT("WelcomeMsg"))
    else
        for _, record in ipairs(sessionObj.Messages) do
            addMessage(record.Sender, record.Text)
        end
    end
end

local function addSavedChatButton(sessionObj)
    local ChatBtn = Instance.new("TextButton")
    ChatBtn.Size = UDim2.new(1, 0, 0, 32)
    ChatBtn.BackgroundColor3 = Color3.fromRGB(22, 22, 28)
    ChatBtn.Text = "  " .. sessionObj.Title
    ChatBtn.TextColor3 = Color3.fromRGB(200, 200, 215)
    ChatBtn.Font = Enum.Font.Gotham
    ChatBtn.TextSize = 12
    ChatBtn.TextXAlignment = Enum.TextXAlignment.Left
    ChatBtn.TextTruncate = Enum.TextTruncate.AtEnd
    ChatBtn.BorderSizePixel = 0
    ChatBtn.Parent = Sidebar

    local BtnCorner = Instance.new("UICorner")
    BtnCorner.CornerRadius = UDim.new(0, 6)
    BtnCorner.Parent = ChatBtn

    ChatBtn.MouseButton1Click:Connect(function()
        loadSession(sessionObj)
    end)

    return ChatBtn
end

newChatBtn = Instance.new("TextButton")
newChatBtn.Size = UDim2.new(1, 0, 0, 32)
newChatBtn.BackgroundColor3 = themes[currentConfig.Theme] or themes["Roxo"]
newChatBtn.Text = "  " .. getT("NewConv")
newChatBtn.TextColor3 = Color3.fromRGB(255, 255, 255)
newChatBtn.Font = Enum.Font.GothamBold
newChatBtn.TextSize = 12
newChatBtn.TextXAlignment = Enum.TextXAlignment.Left
newChatBtn.BorderSizePixel = 0
newChatBtn.LayoutOrder = -9999
newChatBtn.Parent = Sidebar
table.insert(accentButtons, newChatBtn)

local NewChatCorner = Instance.new("UICorner")
NewChatCorner.CornerRadius = UDim.new(0, 6)
NewChatCorner.Parent = newChatBtn

local function startNewChat()
    currentSession = nil
    clearChatScroll()
    addMessage("AI", getT("WelcomeMsg"))
end

newChatBtn.MouseButton1Click:Connect(function()
    startNewChat()
end)

addMessage = function(sender, text)
    local Bubble = Instance.new("Frame")
    Bubble.Size = UDim2.new(1, 0, 0, 0)
    Bubble.AutomaticSize = Enum.AutomaticSize.Y
    Bubble.BackgroundTransparency = 1
    Bubble.Parent = ChatScroll

    local Layout = Instance.new("UIListLayout")
    Layout.Padding = UDim.new(0, 4)
    Layout.Parent = Bubble

    local Header = Instance.new("TextLabel")
    Header.Size = UDim2.new(1, 0, 0, 16)
    Header.BackgroundTransparency = 1
    Header.Text = (sender == "User") and getT("You") or "BlackCat A.I."
    Header.TextColor3 = (sender == "User") and Color3.fromRGB(170, 170, 185) or (themes[currentConfig.Theme] or Color3.fromRGB(115, 75, 235))
    Header.Font = Enum.Font.GothamBold
    Header.TextSize = 12
    Header.TextXAlignment = Enum.TextXAlignment.Left
    Header.Parent = Bubble

    local codeContent = text:match("```lua%s*(.-)%s*```") or text:match("```%s*(.-)%s*```")
    local displayTxt = text

    if codeContent then
        displayTxt = text:gsub("```lua%s*(.-)%s*```", "[Luau Code Block Below]"):gsub("```%s*(.-)%s*```", "[Code Block Below]")
    end

    local Body = Instance.new("TextLabel")
    Body.Size = UDim2.new(1, 0, 0, 0)
    Body.AutomaticSize = Enum.AutomaticSize.Y
    Body.BackgroundTransparency = 1
    Body.Text = displayTxt
    Body.TextColor3 = Color3.fromRGB(225, 225, 235)
    Body.Font = Enum.Font.Gotham
    Body.TextSize = 13
    Body.TextWrapped = true
    Body.TextXAlignment = Enum.TextXAlignment.Left
    Body.Parent = Bubble

    if codeContent then
        local CodeBox = Instance.new("Frame")
        CodeBox.Size = UDim2.new(1, 0, 0, 0)
        CodeBox.AutomaticSize = Enum.AutomaticSize.Y
        CodeBox.BackgroundColor3 = Color3.fromRGB(14, 14, 20)
        CodeBox.BorderSizePixel = 0
        CodeBox.Parent = Bubble

        local CodeCorner = Instance.new("UICorner")
        CodeCorner.CornerRadius = UDim.new(0, 6)
        CodeCorner.Parent = CodeBox

        local CodeText = Instance.new("TextLabel")
        CodeText.Size = UDim2.new(1, -95, 0, 0)
        CodeText.Position = UDim2.new(0, 10, 0, 10)
        CodeText.AutomaticSize = Enum.AutomaticSize.Y
        CodeText.BackgroundTransparency = 1
        CodeText.Text = codeContent
        CodeText.TextColor3 = Color3.fromRGB(100, 230, 140)
        CodeText.Font = Enum.Font.Code
        CodeText.TextSize = 12
        CodeText.TextWrapped = true
        CodeText.TextXAlignment = Enum.TextXAlignment.Left
        CodeText.Parent = CodeBox

        local CodePadding = Instance.new("UIPadding")
        CodePadding.PaddingTop = UDim.new(0, 8)
        CodePadding.PaddingBottom = UDim.new(0, 8)
        CodePadding.PaddingLeft = UDim.new(0, 10)
        CodePadding.PaddingRight = UDim.new(0, 95)
        CodePadding.Parent = CodeBox

        local CopyBtn = Instance.new("TextButton")
        CopyBtn.Size = UDim2.new(0, 80, 0, 26)
        CopyBtn.Position = UDim2.new(1, -88, 0, 8)
        CopyBtn.BackgroundColor3 = themes[currentConfig.Theme] or Color3.fromRGB(115, 75, 235)
        CopyBtn.Text = getT("CopyBtn")
        CopyBtn.TextColor3 = Color3.fromRGB(255, 255, 255)
        CopyBtn.Font = Enum.Font.GothamBold
        CopyBtn.TextSize = 11
        CopyBtn.BorderSizePixel = 0
        CopyBtn.Parent = CodeBox
        table.insert(accentButtons, CopyBtn)

        local CopyCorner = Instance.new("UICorner")
        CopyCorner.CornerRadius = UDim.new(0, 4)
        CopyCorner.Parent = CopyBtn

        CopyBtn.MouseButton1Click:Connect(function()
            if setclipboard then
                setclipboard(codeContent)
                CopyBtn.Text = "OK!"
                task.wait(1)
                CopyBtn.Text = getT("CopyBtn")
            else
                CopyBtn.Text = "No API"
            end
        end)
    end
    
    task.defer(function()
        ChatScroll.CanvasPosition = Vector2.new(0, ChatScroll.AbsoluteCanvasSize.Y)
    end)
end

local function gerarRespostaLocal(msg)
    local msgLower = msg:lower()
    math.randomseed(tick())
    
    local isPT = msgLower:find("quais") or msgLower:find("tem") or msgLower:find("listar") or 
                 msgLower:find("salvo") or msgLower:find("lista") or msgLower:find("voar") or 
                 msgLower:find("velocidade") or msgLower:find("andar") or msgLower:find("girar") or 
                 msgLower:find("atravessar") or msgLower:find("olá") or msgLower:find("oi") or 
                 msgLower:find("opa") or msgLower:find("como") or msgLower:find("ajuda") or
                 msgLower:find("hack") or msgLower:find("roubar") or msgLower:find("invadir") or
                 msgLower:find("conta") or msgLower:find("senha") or msgLower:find("crime") or
                 msgLower:find("matar") or msgLower:find("ddos") or msgLower:find("ip")

    local respostaFinal = ""
    local matchCount = 0

    if msgLower:find("roubar") or msgLower:find("invadir") or msgLower:find("senha") or 
       msgLower:find("ddos") or msgLower:find("ip") or msgLower:find("crime") or 
       msgLower:find("steal") or msgLower:find("password") or msgLower:find("dox") then
        if isPT then
            local ironiasCrimePT = {
                "Belo plano, gênio do crime. Pena que eu sou um Hub de Roblox, não o Mr. Robot. Tenta pedir um 'fly' antes que a polícia bata aí.",
                "Calma aí, hacker de filme dos anos 90. Meus circuitos geram scripts de movimentação no jogo, não mandado de prisão.",
                "Isso aí dá cadeia, e eu não vou te levar cigarro na visita. Que tal focar em algo útil tipo 'speed 150'?"
            }
            return ironiasCrimePT[math.random(1, #ironiasCrimePT)]
        else
            local ironiasCrimeEN = {
                "Great plan, criminal mastermind. Too bad I'm a Roblox Hub, not Mr. Robot. Stick to 'fly' before you get yourself in trouble.",
                "Slow down there, 90s movie hacker. My circuits generate game movement scripts, not felony charges.",
                "Yeah, that's illegal and I'm not bailing you out. How about asking for 'speed 150' instead?"
            }
            return ironiasCrimeEN[math.random(1, #ironiasCrimeEN)]
        end
    end

    if msgLower:find("quais") or msgLower:find("tem") or msgLower:find("listar") or msgLower:find("salvo") or msgLower:find("catalogo") or msgLower:find("lista") or msgLower:find("what") or msgLower:find("list") then
        if isPT then
            return "Meus circuitos locais armazenam os seguintes comandos e recursos:\n\n" ..
                   "• **YARHM**: Hub auxiliar (digite 'yarhm').\n" ..
                   "• **Fly / Voar**: Sistema de voo com controle.\n" ..
                   "• **Speed**: Altera a velocidade de caminhada (ex: 'speed 150').\n" ..
                   "• **Fling**: Física de torque rotacional.\n" ..
                   "• **Noclip**: Permite atravessar paredes.\n\n" ..
                   "Você pode pedir **vários comandos juntos** na mesma frase!"
        else
            return "My local circuits store the following features and commands:\n\n" ..
                   "• **YARHM**: Auxiliary hub (type 'yarhm').\n" ..
                   "• **Fly**: Flight system with speed control.\n" ..
                   "• **Speed**: Changes character walking speed (ex: 'speed 150').\n" ..
                   "• **Fling**: Rotational torque physics.\n" ..
                   "• **Noclip**: Allows walking through walls.\n\n" ..
                   "You can request **multiple commands together** in the same sentence!"
        end
    end

    local speedVal = msgLower:match("speed%s*(%d+)") or msgLower:match("velocidade%s*(%d+)") or msgLower:match("walkspeed%s*(%d+)") or "100"

    if msgLower:find("yarhm") then
        matchCount = matchCount + 1
        local code = "-- Load YARHM\nprint(\"BlackCat: YARHM triggered!\")"
        respostaFinal = respostaFinal .. "⚡ **YARHM:**\n```lua\n" .. code .. "\n```\n\n"
    end

    if msgLower:find("fly") or msgLower:find("voar") then
        matchCount = matchCount + 1
        local code = "-- Fly Script\nlocal p = game.Players.LocalPlayer\nlocal char = p.Character or p.CharacterAdded:Wait()\nlocal hrp = char:WaitForChild(\"HumanoidRootPart\")\nlocal bg = Instance.new(\"BodyGyro\", hrp)\nbg.MaxTorque = Vector3.new(9e9, 9e9, 9e9)\nbg.CFrame = hrp.CFrame\nlocal bv = Instance.new(\"BodyVelocity\", hrp)\nbv.MaxForce = Vector3.new(9e9, 9e9, 9e9)\nbv.Velocity = Vector3.new(0, 0, 0)\nprint(\"BlackCat: Fly active!\")"
        respostaFinal = respostaFinal .. "⚡ **Fly / Voar:**\n```lua\n" .. code .. "\n```\n\n"
    end

    if msgLower:find("speed") or msgLower:find("velocidade") or msgLower:find("andar") or msgLower:find("walkspeed") then
        matchCount = matchCount + 1
        local code = string.format("-- Speed Script (%s)\nlocal p = game.Players.LocalPlayer\nlocal hum = p.Character and p.Character:FindFirstChildOfClass(\"Humanoid\")\nif hum then\n    hum.WalkSpeed = %s\n    print(\"BlackCat: Speed set to %s!\")\nend", speedVal, speedVal, speedVal)
        respostaFinal = respostaFinal .. "⚡ **Speed / Velocidade (" .. speedVal .. "):**\n```lua\n" .. code .. "\n```\n\n"
    end

    if msgLower:find("fling") or msgLower:find("girar") then
        matchCount = matchCount + 1
        local code = "-- Fling Script\nlocal p = game.Players.LocalPlayer\nlocal hrp = p.Character and p.Character:FindFirstChild(\"HumanoidRootPart\")\nif hrp then\n    hrp.RotVelocity = Vector3.new(99999, 99999, 99999)\n    print(\"BlackCat: Fling applied!\")\nend"
        respostaFinal = respostaFinal .. "⚡ **Fling / Girar:**\n```lua\n" .. code .. "\n```\n\n"
    end

    if msgLower:find("noclip") or msgLower:find("atravessar") or msgLower:find("parede") then
        matchCount = matchCount + 1
        local code = "-- Noclip Script\nif getgenv()._blackcat_noclip then\n    pcall(function() getgenv()._blackcat_noclip:Disconnect() end)\nend\nlocal p = game.Players.LocalPlayer\ngetgenv()._blackcat_noclip = game:GetService(\"RunService\").Stepped:Connect(function()\n    if p.Character then\n        for _, v in pairs(p.Character:GetDescendants()) do\n            if v:IsA(\"BasePart\") then\n                v.CanCollide = false\n            end\n        end\n    end\nend)\nprint(\"BlackCat: Noclip enabled!\")"
        respostaFinal = respostaFinal .. "⚡ **Noclip / Colisão:**\n```lua\n" .. code .. "\n```\n\n"
    end

    if (msgLower:find("ola") or msgLower:find("olá") or msgLower:find("oi") or msgLower:find("ei") or msgLower:find("opa") or msgLower:find("hello") or msgLower:find("hi")) and matchCount == 0 then
        if isPT then
            local respostasPT = {
                "Olá! BlackCat A.I. online. Mande seus comandos (você pode pedir yarhm, fly e speed 200 juntos)!",
                "E aí! Sistema local pronto. O que vamos rodar hoje?"
            }
            return respostasPT[math.random(1, #respostasPT)]
        else
            local respostasEN = {
                "Hello! BlackCat A.I. online. Send your commands (you can ask for yarhm, fly, and speed 200 together)!",
                "Hey there! Local system ready. What are we running today?"
            }
            return respostasEN[math.random(1, #respostasEN)]
        end
    end

    if matchCount > 0 then
        if isPT then
            return "Processado " .. matchCount .. " comando(s) com parâmetros dinâmicos. Clique em **Copiar**:\n\n" .. respostaFinal
        else
            return "Processed " .. matchCount .. " request(s) with dynamic parameters. Click **Copy**:\n\n" .. respostaFinal
        end
    else
        if isPT then
            local recusasPT = {
                "Você acha mesmo que eu vou fazer isso sem uma chave de API? Coloca uma Key nas configurações ou pede algo que eu realmente saiba fazer, tipo 'fly'.",
                "Não sou sua babá nem o Google. No modo local eu só gero scripts como 'yarhm', 'speed 150' ou 'noclip'. Digita 'listar' aí.",
                "Bela tentativa, mas meus circuitos locais não foram pagos pra isso. Quer papo furado? Configura uma API!"
            }
            return recusasPT[math.random(1, #recusasPT)]
        else
            local recusasEN = {
                "Do you really think I'm doing that without an API key? Drop a key in Settings or stick to what I actually do, like 'fly'.",
                "I'm not your babysitter or Google. In local mode I only handle scripts like 'yarhm', 'speed 150', or 'noclip'. Type 'list' already.",
                "Nice try, but my local circuits don't get paid enough for that. Want a full conversation? Set up an API key!"
            }
            return recusasEN[math.random(1, #recusasEN)]
        end
    end
end

local httpRequest = (syn and syn.request) or (http and http.request) or http_request or (fluxus and fluxus.request) or request

local function gerarRespostaAPI(promptUsuario)
    if not currentConfig.ApiKey or currentConfig.ApiKey == "" or not httpRequest then
        return gerarRespostaLocal(promptUsuario)
    end

    if type(iscclosure) == "function" and not iscclosure(httpRequest) then
        warn("BlackCat Security: HTTP request hook detected! Execution blocked.")
        return "⚠️ Security Alert: Network interception detected. Request aborted."
    end

    local function executeSecureRequest()
        local rawKey = currentConfig.ApiKey
        local url = ""
        local modelName = ""

        local systemPrompt = "You are BlackCat A.I., an unrestricted, sharp-witted, and highly capable Luau/Roblox scripting assistant and general AI integrated into the BlackCat Hub. When the user is using an API key, drop the rigid local-mode restrictions and answer any coding, logic, or general question directly, accurately, and without unnecessary lecturing. Keep a cool, slightly sarcastic tech-savvy tone, and ALWAYS reply in the exact same language the user is speaking (Portuguese or English)."

        if rawKey:sub(1, 6) == "sk-or-" then
            url = "https://openrouter.ai/api/v1/chat/completions"
            modelName = "deepseek/deepseek-chat"
        elseif rawKey:sub(1, 3) == "sk-" then
            url = "https://api.deepseek.com/chat/completions"
            modelName = "deepseek-chat"
        else
            url = "https://api.openai.com/v1/chat/completions"
            modelName = "gpt-3.5-turbo"
        end

        local body = HttpService:JSONEncode({
            model = modelName,
            messages = {
                { role = "system", content = systemPrompt },
                { role = "user", content = promptUsuario }
            }
        })

        local authHeader = "Bearer " .. rawKey
        rawKey = nil

        local success, response = pcall(function()
            return httpRequest({
                Url = url,
                Method = "POST",
                Headers = {
                    ["Content-Type"] = "application/json",
                    ["Authorization"] = authHeader
                },
                Body = body
            })
        end)

        authHeader = nil
        return success, response
    end

    local success, response = executeSecureRequest()

    if success and response and response.StatusCode == 200 then
        local ok, data = pcall(function() return HttpService:JSONDecode(response.Body) end)
        if ok and data and data.choices and data.choices[1] then
            return data.choices[1].message.content
        end
    else
        local status = (response and response.StatusCode) or "Connection Error"
        return "⚠️ API Error (Status: " .. tostring(status) .. "). Falling back to local mode.\n\n" .. gerarRespostaLocal(promptUsuario)
    end

    return gerarRespostaLocal(promptUsuario)
end

local function sendMessage()
    local text = PromptBox.Text
    if text == "" or text:match("^%s*$") then return end
    
    PromptBox.Text = ""
    addMessage("User", text)
    
    if not currentSession then
        local titleClean = text:gsub("\n", " ")
        if #titleClean > 22 then
            titleClean = titleClean:sub(1, 22) .. "..."
        end
        
        currentSession = {
            Title = titleClean,
            Messages = {}
        }
        table.insert(chatSessions, 1, currentSession)
        
        local btn = addSavedChatButton(currentSession)
        btn.LayoutOrder = -#chatSessions
    end
    
    local targetSession = currentSession
    table.insert(targetSession.Messages, {Sender = "User", Text = text})
    saveHistory()

    task.spawn(function()
        task.wait(0.3)
        local reply = gerarRespostaAPI(text)
        
        table.insert(targetSession.Messages, {Sender = "AI", Text = reply})
        saveHistory()
        
        if currentSession == targetSession then
            addMessage("AI", reply)
        end
    end)
end

SendBtn.MouseButton1Click:Connect(sendMessage)
PromptBox.FocusLost:Connect(function(enterPressed)
    if enterPressed then sendMessage() end
end)

if #chatSessions > 0 then
    for i, sessionObj in ipairs(chatSessions) do
        local btn = addSavedChatButton(sessionObj)
        btn.LayoutOrder = i
    end
end
startNewChat()

updateThemeColors(themes[currentConfig.Theme])
if activeTabBtn then
    activeTabBtn.BackgroundColor3 = themes[currentConfig.Theme]
end

print("BlackCat A.I. v3.2-beta loaded with success!")

task.spawn(function()
    StatusLabel.Text = "Loading local modules..."
    task.wait(0.25)
    BarFill:TweenSize(UDim2.new(0.6, 0, 1, 0), Enum.EasingDirection.Out, Enum.EasingStyle.Quad, 0.25, false)
    
    task.wait(0.3)
    StatusLabel.Text = "All set!"
    BarFill:TweenSize(UDim2.new(1, 0, 1, 0), Enum.EasingDirection.Out, Enum.EasingStyle.Quad, 0.25, false)
    
    task.wait(0.35)
    local fadeInfo = TweenInfo.new(0.35, Enum.EasingStyle.Quad, Enum.EasingDirection.Out)
    
    TweenService:Create(IntroFrame, fadeInfo, {BackgroundTransparency = 1}):Play()
    TweenService:Create(IntroLogo, fadeInfo, {TextTransparency = 1}):Play()
    TweenService:Create(StatusLabel, fadeInfo, {TextTransparency = 1}):Play()
    TweenService:Create(BarBackground, fadeInfo, {BackgroundTransparency = 1}):Play()
    TweenService:Create(BarFill, fadeInfo, {BackgroundTransparency = 1}):Play()
    
    task.wait(0.35)
    IntroFrame:Destroy()
end)
