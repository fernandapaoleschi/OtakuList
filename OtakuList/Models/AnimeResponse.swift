import Foundation

struct AnimeResponse: Decodable { //responde um anime
    let data: Anime
}

struct Anime: Decodable, Identifiable {
    let malId: Int
    let title: String
    let titleJapanese: String?
    let synopsis: String?
    let score: Double?
    let episodes: Int?
    let status: String?
    let year: Int?
    let images: AnimeImages
    
    var id: Int {
        malId
    }
    
    enum CodingKeys: String, CodingKey {
        case malId = "mal_id"
        case title
        case titleJapanese = "title_japanese"
        case synopsis
        case score
        case episodes
        case status
        case year
        case images
    }
}

struct AnimeImages: Decodable {
    let jpg: AnimeImageJPG
}

struct AnimeImageJPG: Decodable {
    let imageUrl: String?
    let largeImageUrl: String?
    
    enum CodingKeys: String, CodingKey {
        case imageUrl = "image_url"
        case largeImageUrl = "large_image_url"
    }
}
struct SearchAnimeResponse: Decodable {
    let data: [Anime]                   //responde vários animes
}
