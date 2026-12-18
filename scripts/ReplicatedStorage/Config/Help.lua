--!strict
-- Écran « Commandes et conseils ». Au clavier, les touches viennent des réglages du joueur.
return {
	Gamepad = {
		"Interagir : X", "Sacoche : Y", "Fermer : B", "Grande carte : croix bas", "Réglages : croix haut",
		"Viser : LT", "Tirer à blanc : RT",
	},
	Touch = { "Touche les boutons affichés à l'écran.", "Près d'une caisse, « Viser » s'allume et s'éteint d'un appui." },
	Keyboard = { "Se déplacer : ZQSD ou flèches" },
	Tips = {
		"Vends ton butin au receleur avant de te faire prendre : une arrestation te le confisque.",
		"L'argent en banque est à l'abri. L'argent liquide, non.",
		"La recherche baisse si la police ne te voit plus. Change de rue ou cache-toi dans un bâtiment.",
		"Une fenêtre se casse sans outil, mais le bruit attire la police.",
		"Au niveau 3, un pistolet factice suffit pour faire peur à un caissier. Chaque tir aggrave la recherche.",
		"Un quartier au-dessus de ton niveau reste ouvert, mais il est plus difficile.",
	},
}
