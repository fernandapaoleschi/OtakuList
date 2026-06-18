//
//  BibliotecaControleService.swift
//  OtakuList
//
//  Created by Fernanda Paoleschi Santos on 25/05/26.
//

import Foundation

struct BibliotecaControleService {
    
    static func garantirTemporadaExiste(anime: AnimeBiblioteca) {
        while anime.episodiosPorTemporada.count < anime.temporadaAtual {
            anime.episodiosPorTemporada.append(12)
        }
    }
    
    static func quantidadeEpisodiosDaTemporadaAtual(anime: AnimeBiblioteca) -> Int {
        garantirTemporadaExiste(anime: anime)
        
        let indice = anime.temporadaAtual - 1
        
        if anime.episodiosPorTemporada.indices.contains(indice) {
            return anime.episodiosPorTemporada[indice]
        }
        
        return 12
    }
    
    static func alterarQuantidadeEpisodiosDaTemporadaAtual(
        anime: AnimeBiblioteca,
        novaQuantidade: Int
    ) {
        garantirTemporadaExiste(anime: anime)
        
        let indice = anime.temporadaAtual - 1
        
        if anime.episodiosPorTemporada.indices.contains(indice) {
            anime.episodiosPorTemporada[indice] = max(1, novaQuantidade)
        }
    }
    
    static func chaveEpisodio(
        temporada: Int,
        episodio: Int
    ) -> String {
        "\(temporada)-\(episodio)"
    }
    
    static func episodioFoiAssistido(
        anime: AnimeBiblioteca,
        episodio: Int
    ) -> Bool {
        let chave = chaveEpisodio(
            temporada: anime.temporadaAtual,
            episodio: episodio
        )
        
        return anime.episodiosAssistidos.contains(chave)
    }
    
    static func alternarEpisodio(
        anime: AnimeBiblioteca,
        episodio: Int
    ) {
        let chave = chaveEpisodio(
            temporada: anime.temporadaAtual,
            episodio: episodio
        )
        
        var episodios = anime.episodiosAssistidos
        
        if episodios.contains(chave) {
            episodios.removeAll { episodioSalvo in
                episodioSalvo == chave
            }
        } else {
            episodios.append(chave)
        }
        
        anime.episodiosAssistidos = episodios.sorted()
    }
    
    static func quantidadeAssistidaNaTemporadaAtual(anime: AnimeBiblioteca) -> Int {
        let prefixoTemporada = "\(anime.temporadaAtual)-"
        
        return anime.episodiosAssistidos.filter { chave in
            chave.hasPrefix(prefixoTemporada)
        }.count
    }
    
    static func alterarStatus(
        anime: AnimeBiblioteca,
        novoStatus: String
    ) {
        anime.statusUsuario = novoStatus
    }
    
    static func alterarTemporada(
        anime: AnimeBiblioteca,
        novaTemporada: Int
    ) {
        anime.temporadaAtual = max(1, novaTemporada)
        garantirTemporadaExiste(anime: anime)
    }
    
    static func limparEpisodiosDaTemporadaAtual(anime: AnimeBiblioteca) {
        let prefixoTemporada = "\(anime.temporadaAtual)-"
        
        anime.episodiosAssistidos.removeAll { chave in
            chave.hasPrefix(prefixoTemporada)
        }
    }
}
