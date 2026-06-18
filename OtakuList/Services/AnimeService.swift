import Foundation


//todas as telas usam o service
final class AnimeService {
    
    static let shared = AnimeService()
    
    private init() {}
    
    
    //primeiro método de buscar animes por ID
    func buscarAnimePorId(id: Int) async throws -> Anime {
        guard let url = URL(string: "https://api.jikan.moe/v4/anime/\(id)") else {
            throw URLError(.badURL)
        }
        
        let (data, response) = try await URLSession.shared.data(from: url)
        
        guard let httpResponse = response as? HTTPURLResponse,
              200...299 ~= httpResponse.statusCode else {
            throw URLError(.badServerResponse)
        }
        
        let animeResponse = try JSONDecoder().decode(AnimeResponse.self, from: data)
        return animeResponse.data
    }
    
    func pesquisarAnimes(nome: String) async throws -> [Anime] {
        let textoBusca = nome.addingPercentEncoding(withAllowedCharacters: .urlQueryAllowed) ?? nome
        
        guard let url = URL(string: "https://api.jikan.moe/v4/anime?q=\(textoBusca)") else {
            throw URLError(.badURL)
        }
        
        let (data, response) = try await URLSession.shared.data(from: url)
        
        guard let httpResponse = response as? HTTPURLResponse,
              200...299 ~= httpResponse.statusCode else {
            throw URLError(.badServerResponse)
        }
        
        let resultado = try JSONDecoder().decode(SearchAnimeResponse.self, from: data)
        return resultado.data
    }
    func buscarTopAnimes() async throws -> [Anime] {
        guard let url = URL(string: "https://api.jikan.moe/v4/top/anime?limit=10") else {
            throw URLError(.badURL)
        }
        
        let (data, response) = try await URLSession.shared.data(from: url)
        
        guard let httpResponse = response as? HTTPURLResponse,
              200...299 ~= httpResponse.statusCode else {
            throw URLError(.badServerResponse)
        }
        
        let resultado = try JSONDecoder().decode(SearchAnimeResponse.self, from: data)
        return resultado.data
    }
}
