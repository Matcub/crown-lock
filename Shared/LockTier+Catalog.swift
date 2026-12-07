import Foundation

extension LockTier {
    /// Every tier in order, from common metals through precious metals,
    /// stones, gems and the rarest gems to the stars, ending at the Vault.
    /// Colors are mid-tones so they read on both the watch's black
    /// background and the iPhone's light one.
    static let catalog: [(name: String, color: UInt32)] = [
        // Common metals
        ("Tin", 0x9DA3A8), ("Lead", 0x7D8794), ("Zinc", 0x8FA3AD), ("Brass", 0xCC9E4A),
        ("Copper", 0xCC7345), ("Bronze", 0xB3804D), ("Iron", 0x8C8C94), ("Nickel", 0xA39F80),
        ("Pewter", 0x8A93A0), ("Steel", 0x8FA3B8), ("Aluminum", 0x9AAAB8), ("Chrome", 0x5FB3C2),
        ("Cobalt", 0x4D6FD9), ("Titanium", 0x7388CC), ("Tungsten", 0x8A7F99),
        // Precious metals
        ("Silver", 0xA3ADBA), ("Electrum", 0xCCB14D), ("Rose Gold", 0xD9887A), ("Gold", 0xF2BF33),
        ("Platinum", 0x9FB0C7), ("Palladium", 0xA69FB8), ("Rhodium", 0x8FB8C7), ("Iridium", 0x7A8FD9),
        ("Osmium", 0x5C8AB8), ("Meteorite", 0x8C7A6B),
        // Stones
        ("Quartz", 0xC9A3D9), ("Agate", 0xC26E4D), ("Jasper", 0xB84A3D), ("Onyx", 0x6B6B80),
        ("Obsidian", 0x9A6BD9), ("Hematite", 0x8C5A5A), ("Pyrite", 0xC2AD52), ("Malachite", 0x33A673),
        ("Jade", 0x4DB38C), ("Turquoise", 0x33BFBF), ("Lapis", 0x4D66CC), ("Amber", 0xE6962E),
        ("Coral", 0xF27A66), ("Pearl", 0xC7B8A3), ("Moonstone", 0x99B3D9),
        // Gems
        ("Opal", 0x66C7B8), ("Garnet", 0xB33D4D), ("Amethyst", 0x9966CC), ("Citrine", 0xE6B833),
        ("Peridot", 0x99C23D), ("Topaz", 0xF2A640), ("Aquamarine", 0x4DC2D9), ("Tourmaline", 0xCC5C8C),
        ("Tanzanite", 0x6659CC), ("Spinel", 0xD94D73), ("Zircon", 0x59A6D9), ("Morganite", 0xE699A6),
        ("Kunzite", 0xCC8CC7), ("Iolite", 0x7066C2), ("Sunstone", 0xE6804D), ("Labradorite", 0x5C8099),
        ("Chrysoberyl", 0xB8C24D), ("Alexandrite", 0x6BA690), ("Sapphire", 0x3366E6), ("Ruby", 0xE63347),
        ("Emerald", 0x26B366), ("Diamond", 0x7FD4F2),
        // Rare gems
        ("Black Diamond", 0x7A7A99), ("Pink Diamond", 0xF27AB3), ("Blue Diamond", 0x4DA6FF),
        ("Red Diamond", 0xF24D4D), ("Painite", 0xC2664D), ("Taaffeite", 0xB380CC), ("Benitoite", 0x4D80F2),
        ("Grandidierite", 0x4DB3A6), ("Musgravite", 0x8C8CB3), ("Jadeite", 0x40BF80),
        ("Star Sapphire", 0x6680F2), ("Star Ruby", 0xF25C6B), ("Fire Opal", 0xFF8040),
        ("Cat's Eye", 0xC2B84D), ("Black Opal", 0x5C6BB3), ("Red Beryl", 0xE6406B),
        ("Serendibite", 0x5966A6), ("Poudretteite", 0xE68CCC),
        // The stars
        ("Starlight", 0xA6B8FF), ("Comet", 0x80D9F2), ("Nebula", 0xB366E6), ("Aurora", 0x59E6A6),
        ("Eclipse", 0x8073B3), ("Meteor", 0xF28C40), ("Solar", 0xFFB833), ("Lunar", 0xB3C2D9),
        ("Stellar", 0x8CB3FF), ("Cosmic", 0x9973F2), ("Quasar", 0x66CCFF), ("Pulsar", 0xE673E6),
        ("Supernova", 0xFF6640), ("Galaxy", 0x7F66E6), ("Nova", 0xFFD24D), ("Singularity", 0xA680D9),
        ("Infinity", 0x4DE6D9), ("Eternity", 0xD9A6FF), ("Mythic", 0xF2668C),
        // Never ends
        ("Vault", 0xD94D4D),
    ]
}
