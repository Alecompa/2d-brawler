extends RefCounted

# In arena order. Each row holds three sky colors, the sun, and two neon accents.
const THEMES = [
	["120b36", "5f208a", "f02a92", "ff976e", "ff379c", "29cdff"],
	["080e34", "163b92", "8257fc", "ff84e1", "ad5aff", "31e6fa"],
	["051636", "005782", "08c7b7", "dcffab", "39ecc4", "c564f7"],
	["200833", "831561", "fc5149", "ffdb70", "ff4b56", "ffa35a"],
	["100636", "44298b", "9452fd", "82ffff", "745dff", "ff46b9"],
	["170e42", "71255c", "ed5445", "ffe397", "ff637b", "ffa439"],
	["0b1034", "263083", "8552dd", "80ebff", "38e0ff", "ff498d"],
	["060f26","063a56","147589","ffe77c","39ecc4","ffff75"]
]

const SUN_X = [160, 95, 208, 140, 230, 182, 128, 160]
