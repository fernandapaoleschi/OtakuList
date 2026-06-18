//
//  ControleDeEpView.swift
//  OtakuList
//
//  Created by Fernanda Paoleschi Santos on 21/05/26.
//

import SwiftUI
import SwiftData

struct AnimeBibliotecaDetalhesView: View {
    
    @Bindable var anime: AnimeBiblioteca
    
    private let statusOpcoes = [
        "Assistindo",
        "Pausado",
        "Abandonado"
    ]
    
    private let colunasEpisodios = [
        GridItem(.flexible()),
        GridItem(.flexible()),
        GridItem(.flexible()),
        GridItem(.flexible())
    ]
    
    var body: some View {
        ZStack {
            LinearGradient(
                gradient: Gradient(colors: [
                    Color(red: 136/255, green: 0/255, blue: 210/255).opacity(0.4),
                    Color(red: 17/255, green: 0/255, blue: 26/255),
                    Color(red: 17/255, green: 0/255, blue: 26/255),
                    Color(red: 136/255, green: 0/255, blue: 210/255).opacity(0.4)
                ]),
                startPoint: .bottomTrailing,
                endPoint: .topLeading
            )
            .ignoresSafeArea()
            
            ScrollView {
                VStack(spacing: 20) {
                    
                    imagemAnime
                    
                    tituloAnime
                    
                    controleStatus
                    
                    controleTemporada
                    
                    controleEpisodios
                }
                .padding(.top, 24)
                .padding(.bottom, 100)
            }
        }
        .navigationBarTitleDisplayMode(.inline)
        .toolbarColorScheme(.dark, for: .navigationBar)
    }
    
    // MARK: - Imagem
    
    private var imagemAnime: some View {
        ZStack {
            RoundedRectangle(cornerRadius: 24)
                .fill(Color.white.opacity(0.15))
            
            if let imageUrl = anime.largeImageUrl ?? anime.imageUrl,
               let url = URL(string: imageUrl) {
                
                AsyncImage(url: url) { phase in
                    switch phase {
                    case .empty:
                        ProgressView()
                            .tint(.white)
                        
                    case .success(let image):
                        image
                            .resizable()
                            .scaledToFill()
                        
                    case .failure:
                        Image(systemName: "photo")
                            .font(.largeTitle)
                            .foregroundStyle(.white.opacity(0.6))
                        
                    @unknown default:
                        EmptyView()
                    }
                }
            } else {
                Image(systemName: "photo")
                    .font(.largeTitle)
                    .foregroundStyle(.white.opacity(0.6))
            }
        }
        .frame(width: 210, height: 310)
        .clipped()
        .clipShape(RoundedRectangle(cornerRadius: 24))
        .shadow(radius: 12)
    }
    
    // MARK: - Título
    
    private var tituloAnime: some View {
        VStack(spacing: 10) {
            Text(anime.title)
                .font(.largeTitle)
                .bold()
                .foregroundStyle(.white)
                .multilineTextAlignment(.center)
                .padding(.horizontal, 24)
            
            if let score = anime.score {
                HStack(spacing: 8) {
                    Image(systemName: "star.fill")
                        .foregroundStyle(.white)
                    
                    Text(String(format: "%.1f", score))
                        .bold()
                        .foregroundStyle(.white)
                }
                .padding(.horizontal, 16)
                .padding(.vertical, 8)
                .background(Color.white.opacity(0.22))
                .clipShape(RoundedRectangle(cornerRadius: 16))
            }
        }
    }
    
    // MARK: - Status
    
    private var controleStatus: some View {
        VStack(alignment: .leading, spacing: 12) {
            Text("Status")
                .font(.headline)
                .foregroundStyle(.white)
            
            Picker("Status", selection: $anime.statusUsuario) {
                ForEach(statusOpcoes, id: \.self) { status in
                    Text(status)
                        .tag(status)
                }
            }
            .pickerStyle(.segmented)
        }
        .padding()
        .background(Color.white.opacity(0.18))
        .clipShape(RoundedRectangle(cornerRadius: 20))
        .padding(.horizontal, 16)
    }
    
    // MARK: - Temporada
    
    private var controleTemporada: some View {
        VStack(alignment: .leading, spacing: 12) {
            Text("Temporada")
                .font(.headline)
                .foregroundStyle(.white)
            
            Stepper(value: $anime.temporadaAtual, in: 1...50) {
                Text("Temporada \(anime.temporadaAtual)")
                    .foregroundStyle(.white)
                    .font(.headline)
            }
        }
        .padding()
        .background(Color.white.opacity(0.18))
        .clipShape(RoundedRectangle(cornerRadius: 20))
        .padding(.horizontal, 16)
    }
    
    // MARK: - Episódios
    
    private var controleEpisodios: some View {
        VStack(alignment: .leading, spacing: 16) {
            HStack {
                Text("Controle de EP")
                    .font(.title2)
                    .bold()
                    .foregroundStyle(.white)
                
                Spacer()
                
                Text("\(anime.episodiosAssistidos.count)/\(quantidadeEpisodios)")
                    .font(.headline)
                    .foregroundStyle(.white.opacity(0.8))
            }
            
            Stepper(value: Binding(
                get: { quantidadeEpisodios },
                set: { novoValor in
                    var lista = anime.episodiosPorTemporada
                    while lista.count < anime.temporadaAtual {
                        lista.append(12)
                    }
                    lista[anime.temporadaAtual - 1] = max(1, novoValor)
                    anime.episodiosPorTemporada = lista
                }
            ), in: 1...999) {
                Text("\(quantidadeEpisodios) episódios")
                    .foregroundStyle(.white)
                    .font(.subheadline)
            }
            
            LazyVGrid(columns: colunasEpisodios, spacing: 12) {
                ForEach(1...quantidadeEpisodios, id: \.self) { episodio in
                    botaoEpisodio(episodio)
                }
            }
        }
        .padding()
        .background(Color.white.opacity(0.18))
        .clipShape(RoundedRectangle(cornerRadius: 20))
        .padding(.horizontal, 16)
    }

    
    private func botaoEpisodio(_ episodio: Int) -> some View {
        let assistido = BibliotecaControleService.episodioFoiAssistido(
            anime: anime,
            episodio: episodio
        )
        
        return Button {
            BibliotecaControleService.alternarEpisodio(
                anime: anime,
                episodio: episodio
            )
        } label: {
            Text("\(episodio)")
                .font(.headline)
                .bold()
                .foregroundStyle(assistido ? .black : .white)
                .frame(maxWidth: .infinity)
                .padding(.vertical, 10)
                .background(
                    assistido
                    ? Color.green
                    : Color.white.opacity(0.18)
                )
                .clipShape(RoundedRectangle(cornerRadius: 12))
        }
    }
    
    private var quantidadeEpisodios: Int {
        let index = anime.temporadaAtual - 1
        if index < anime.episodiosPorTemporada.count {
            return max(1, anime.episodiosPorTemporada[index])
        }
        return anime.episodes ?? 12
    }
}

#Preview {
    let anime = AnimeBiblioteca(
        malId: 1,
        title: "Jujutsu Kaisen",
        imageUrl: nil,
        largeImageUrl: nil,
        synopsis: "Sinopse de teste",
        score: 8.7,
        episodes: 24,
        status: "Finished Airing",
        year: 2020
    )
    
    NavigationStack {
        AnimeBibliotecaDetalhesView(anime: anime)
    }
    .modelContainer(for: AnimeBiblioteca.self, inMemory: true)
}

