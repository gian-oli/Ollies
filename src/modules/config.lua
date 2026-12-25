local Config = {
	Name = "Ollies",
	Version = "0.1.0",
	ToggleKey = Enum.KeyCode.RightControl,

	Window = {
		Width = 420,
		Height = 280,
		MinWidth = 260,
		MinHeight = 160,
		MaxWidth = 760,
		MaxHeight = 520,
		CornerRadius = UDim.new(0, 12),
	},

	Colors = {
		Background = Color3.fromRGB(22, 22, 26),
		Surface = Color3.fromRGB(32, 32, 38),
		Accent = Color3.fromRGB(98, 120, 255),
		Text = Color3.fromRGB(240, 240, 245),
		Muted = Color3.fromRGB(150, 150, 165),
		Border = Color3.fromRGB(54, 54, 64),
	},
}

return Config
