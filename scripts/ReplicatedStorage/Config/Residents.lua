--!strict
-- Profils des habitants, référencés par l'attribut Profile des ResidentZone.
-- Distances en studs. viewAngle : champ de vision total, en degrés.
export type Profile = {
	walkSpeed: number, viewDistance: number, viewAngle: number, closeDistance: number,
	noticeSeconds: number, shirt: Color3, trousers: Color3,
}

return {
	resident_modest = {
		walkSpeed = 5, viewDistance = 22, viewAngle = 100, closeDistance = 3.5, noticeSeconds = 1.5,
		shirt = Color3.fromRGB(150, 120, 170), trousers = Color3.fromRGB(70, 70, 80),
	},
} :: { [string]: Profile }
