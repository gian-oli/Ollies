local Config = {
	Name = "Ollies",
	Version = "0.1.0",
	ToggleKey = Enum.KeyCode.RightControl,

	Window = {
		Width = 368,
		Height = 236,
		MinWidth = 280,
		MinHeight = 180,
		MaxWidth = 680,
		MaxHeight = 460,
		CornerRadius = UDim.new(0, 12),
	},

	Colors = {
		Background = Color3.fromRGB(20, 21, 25),
		Surface = Color3.fromRGB(28, 30, 36),
		Elevated = Color3.fromRGB(36, 39, 47),
		Accent = Color3.fromRGB(110, 133, 255),
		Text = Color3.fromRGB(238, 240, 246),
		Muted = Color3.fromRGB(142, 148, 162),
		Border = Color3.fromRGB(64, 69, 84),
	},
}

return Config
