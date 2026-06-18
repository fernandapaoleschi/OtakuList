import Foundation
import Combine

@MainActor
final class AnimeViewModel: ObservableObject {
    
    @Published var anime: Anime?
    @Published var animesPesquisados: [Anime] = []
    @Published var carregando: Bool = false
    @Published var mensagemErro: String?
    
    func carregarAnime(id: Int) async {
        carregando = true
        mensagemErro = nil
        
        do {
            anime = try await AnimeService.shared.buscarAnimePorId(id: id)
        } catch {
            mensagemErro = "Não foi possível carregar o anime."
            print("Erro ao carregar anime:", error)
        }
        
        carregando = false
    }
    
    func pesquisarAnimes(nome: String) async {
        let nomeLimpo = nome.trimmingCharacters(in: .whitespacesAndNewlines)
        
        guard !nomeLimpo.isEmpty else {
            animesPesquisados = []
            return
        }
        
        carregando = true
        mensagemErro = nil
        
        do {
            animesPesquisados = try await AnimeService.shared.pesquisarAnimes(nome: nomeLimpo)
        } catch {
            mensagemErro = "Não foi possível pesquisar os animes."
            print("Erro ao pesquisar animes:", error)
        }
        
        carregando = false
    }
}
