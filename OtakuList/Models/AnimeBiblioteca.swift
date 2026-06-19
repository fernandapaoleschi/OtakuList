//
//  AnimeBiblioteca.swift
//  OtakuList
//oi

import Foundation
import SwiftData

@Model
class AnimeBiblioteca {
    
    @Attribute(.unique) var malId: Int
    
    var title: String
    var imageUrl: String?
    var largeImageUrl: String?
    var synopsis: String?
    var score: Double?
    var episodes: Int?
    var status: String?
    var year: Int?
    
    var statusUsuario: String
    var temporadaAtual: Int
    var episodiosPorTemporada: [Int]
    var episodiosAssistidos: [String]
    var dataAdicionado: Date
    
    init(
        malId: Int,
        title: String,
        imageUrl: String?,
        largeImageUrl: String?,
        synopsis: String?,
        score: Double?,
        episodes: Int?,
        status: String?,
        year: Int?
    ) {
        self.malId = malId
        self.title = title
        self.imageUrl = imageUrl
        self.largeImageUrl = largeImageUrl
        self.synopsis = synopsis
        self.score = score
        self.episodes = episodes
        self.status = status
        self.year = year
        
        self.statusUsuario = "Assistindo"
        self.temporadaAtual = 1
        self.episodiosPorTemporada = [episodes ?? 12]
        self.episodiosAssistidos = []
        self.dataAdicionado = Date()
    }
}
