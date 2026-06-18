import Foundation
import SwiftData

struct BibliotecaService {
    
    static func animeEstaNaBiblioteca(
        anime: Anime,
        animesSalvos: [AnimeBiblioteca]
    ) -> Bool {
        animesSalvos.contains { animeSalvo in
            animeSalvo.malId == anime.malId
        }
    }
    
    static func adicionar(
        anime: Anime,
        modelContext: ModelContext
    ) {
        let imagemPrincipal = anime.images.jpg.largeImageUrl ?? anime.images.jpg.imageUrl
        
        let animeSalvo = AnimeBiblioteca(
            malId: anime.malId,
            title: anime.title,
            imageUrl: imagemPrincipal,
            largeImageUrl: imagemPrincipal,
            synopsis: anime.synopsis,
            score: anime.score,
            episodes: anime.episodes,
            status: anime.status,
            year: anime.year
        )
        
        modelContext.insert(animeSalvo)
        
        do {
            try modelContext.save()
            print("Anime salvo:", anime.title)
            print("Imagem salva:", imagemPrincipal ?? "sem imagem")
        } catch {
            print("Erro ao salvar anime:", error)
        }
    }
    
    static func remover(
        anime: Anime,
        animesSalvos: [AnimeBiblioteca],
        modelContext: ModelContext
    ) {
        if let animeSalvo = animesSalvos.first(where: { animeSalvo in
            animeSalvo.malId == anime.malId
        }) {
            modelContext.delete(animeSalvo)
            
            do {
                try modelContext.save()
                print("Anime removido:", anime.title)
            } catch {
                print("Erro ao remover anime:", error)
            }
        }
    }
}
