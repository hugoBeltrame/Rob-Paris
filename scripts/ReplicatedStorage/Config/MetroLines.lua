--!strict
-- Réseau de métro du jeu : seules les stations utiles, dans l'ordre réel de chaque ligne.
-- Une station s'ouvre quand son marqueur MetroStation, avec le même Id, est posé sur la carte.
return {
	Stations = {
		metro_etoile = "Charles de Gaulle – Étoile",
		metro_concorde = "Concorde",
		metro_louvre = "Palais Royal – Musée du Louvre",
		metro_chatelet = "Châtelet",
		metro_bastille = "Bastille",
		metro_blanche = "Blanche",
		metro_pigalle = "Pigalle",
		metro_anvers = "Anvers",
		metro_barbes_rochechouart = "Barbès – Rochechouart",
		metro_la_chapelle = "La Chapelle",
		metro_cite = "Cité",
		metro_saint_michel = "Saint-Michel",
		metro_montparnasse = "Montparnasse – Bienvenüe",
		metro_denfert = "Denfert-Rochereau",
		metro_trocadero = "Trocadéro",
		metro_bir_hakeim = "Bir-Hakeim",
		metro_saint_jacques = "Saint-Jacques",
		metro_invalides = "Invalides",
		metro_opera = "Opéra",
		metro_republique = "République",
		metro_abbesses = "Abbesses",
		metro_solferino = "Solférino",
	} :: { [string]: string },
	Lines = {
		{ id = "1", color = Color3.fromRGB(255, 206, 0), stations = { "metro_etoile", "metro_concorde", "metro_louvre", "metro_chatelet", "metro_bastille" } },
		{ id = "2", color = Color3.fromRGB(0, 100, 176), stations = { "metro_etoile", "metro_blanche", "metro_pigalle", "metro_anvers", "metro_barbes_rochechouart", "metro_la_chapelle" } },
		{ id = "4", color = Color3.fromRGB(160, 0, 110), stations = { "metro_barbes_rochechouart", "metro_chatelet", "metro_cite", "metro_saint_michel", "metro_montparnasse", "metro_denfert" } },
		{ id = "6", color = Color3.fromRGB(121, 187, 146), stations = { "metro_etoile", "metro_trocadero", "metro_bir_hakeim", "metro_montparnasse", "metro_denfert", "metro_saint_jacques" } },
		{ id = "8", color = Color3.fromRGB(195, 163, 205), stations = { "metro_invalides", "metro_concorde", "metro_opera", "metro_republique", "metro_bastille" } },
		{ id = "12", color = Color3.fromRGB(0, 120, 80), stations = { "metro_abbesses", "metro_pigalle", "metro_concorde", "metro_solferino", "metro_montparnasse" } },
	},
}
