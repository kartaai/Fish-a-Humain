-- Fish a Human! · UITheme : couleurs, polices et rayons de l'interface (maquettes sources/ui).
local T = {}

T.Navy = Color3.fromRGB(9, 43, 62)
T.Card = Color3.fromRGB(23, 79, 100)
T.CardStroke = Color3.fromRGB(55, 131, 147)
T.Tab = Color3.fromRGB(5, 28, 44)
T.Turq = Color3.fromRGB(84, 232, 210)
T.Yellow = Color3.fromRGB(255, 207, 99)
T.Red = Color3.fromRGB(243, 107, 100)
T.Orange = Color3.fromRGB(255, 148, 87)
T.Green = Color3.fromRGB(72, 222, 150)
T.White = Color3.fromRGB(255, 249, 229)
T.Muted = Color3.fromRGB(176, 204, 222)
T.TextDark = Color3.fromRGB(8, 40, 65)

-- Textes riches : memes teintes en hexadecimal
T.Hex = { Yellow = "#FFCE4D", Turq = "#54F4E3", Red = "#FF8A80", Green = "#7CF0A0", Muted = "#B0CCDE", Grey = "#8FA6B8" }

-- Police epaisse et arrondie
local NUNITO = "rbxasset://fonts/families/Nunito.json"
T.Font = Font.new(NUNITO, Enum.FontWeight.Bold)
T.FontHeavy = Font.new(NUNITO, Enum.FontWeight.Heavy)

T.R = { Panel = 24, Card = 16, Button = 14, Pill = 999 }
T.Design = Vector2.new(900, 520) -- taille de reference, adaptee aux zones sures

return T
