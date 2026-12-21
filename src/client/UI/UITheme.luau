-- Fish a Human! · UITheme : couleurs, polices et rayons de l'interface (maquettes sources/ui).
local T = {}

T.Navy = Color3.fromRGB(8, 40, 65) -- #082841 fonds des fenetres et du HUD
T.Card = Color3.fromRGB(16, 69, 102) -- #104566 cartes et lignes
T.CardStroke = Color3.fromRGB(38, 104, 140)
T.Tab = Color3.fromRGB(6, 30, 50) -- onglets inactifs, rails des jauges
T.Turq = Color3.fromRGB(84, 244, 227) -- #54F4E3
T.Yellow = Color3.fromRGB(255, 206, 77) -- #FFCE4D
T.Red = Color3.fromRGB(236, 88, 80) -- #EC5850
T.Orange = Color3.fromRGB(255, 176, 52)
T.Green = Color3.fromRGB(72, 222, 150)
T.White = Color3.new(1, 1, 1)
T.Muted = Color3.fromRGB(176, 204, 222)
T.TextDark = Color3.fromRGB(8, 40, 65)

-- Textes riches : memes teintes en hexadecimal
T.Hex = { Yellow = "#FFCE4D", Turq = "#54F4E3", Red = "#FF8A80", Green = "#7CF0A0", Muted = "#B0CCDE", Grey = "#8FA6B8" }

-- Police epaisse et arrondie
local NUNITO = "rbxasset://fonts/families/Nunito.json"
T.Font = Font.new(NUNITO, Enum.FontWeight.Bold)
T.FontHeavy = Font.new(NUNITO, Enum.FontWeight.Heavy)

T.R = { Panel = 22, Card = 14, Button = 12, Pill = 999 }
T.Design = Vector2.new(1060, 600) -- taille de reference des maquettes (mise a l'echelle par UIScale)

return T
