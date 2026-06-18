//
//  PaginaAnimeSinopseView.swift
//  OtakuList
//
//  Created by Fernanda Paoleschi Santos on 20/05/26.
//

import SwiftUI
import SwiftData

struct PaginaAnimeSinopseView: View {
    
    @Environment(\.modelContext) private var modelContext
    @Query private var animesSalvos: [AnimeBiblioteca]
    
    @StateObject private var viewModel = AnimeViewModel()
    
    @State private var mostrarSinopseCompleta: Bool = false
    
    let animeId: Int
    
    var body: some View {
        ZStack(alignment: .top) {
            
            Color(red: 17/255, green: 0/255, blue: 26/255)
                .ignoresSafeArea()
            
            if viewModel.carregando {
                ProgressView()
                    .tint(.white)
                
            } else if let anime = viewModel.anime {
                
                imagemTopo(anime)
                    .ignoresSafeArea(edges: .top)
                
                ScrollView {
                    VStack {
                        Spacer()
                            .frame(height: 360)
                        
                        conteudoAnime(anime)
                    }
                }
                .ignoresSafeArea(edges: .top)
                
            } else if let mensagemErro = viewModel.mensagemErro {
                Text(mensagemErro)
                    .foregroundStyle(.white)
                    .font(.headline)
                    .multilineTextAlignment(.center)
                    .padding()
            }
        }
        .task {
            await viewModel.carregarAnime(id: animeId)
        }
        .sheet(isPresented: $mostrarSinopseCompleta) {
            SheetView(
                titulo: viewModel.anime?.title ?? "Sinopse",
                sinopse: viewModel.anime?.synopsis ?? "Sem sinopse disponível."
            )
        }
    }
    
    // MARK: - Imagem do topo
    
    private func imagemTopo(_ anime: Anime) -> some View {
        ZStack(alignment: .bottom) {
            
            if let imageUrl = anime.images.jpg.largeImageUrl,
               let url = URL(string: imageUrl) {
                
                AsyncImage(url: url) { image in
                    image
                        .resizable()
                        .scaledToFill()
                        .frame(maxWidth: .infinity)
                        .frame(height: 560)
                        .clipped()
                } placeholder: {
                    ProgressView()
                        .tint(.white)
                        .frame(maxWidth: .infinity)
                        .frame(height: 560)
                }
                
            } else {
                Rectangle()
                    .fill(Color(red: 17/255, green: 0/255, blue: 26/255))
                    .frame(maxWidth: .infinity)
                    .frame(height: 560)
            }
            
            Rectangle()
                .fill(Color(red: 17/255, green: 0/255, blue: 26/255))
                .frame(height: 300)
                .mask(
                    LinearGradient(
                        gradient: Gradient(colors: [
                            .clear,
                            .black.opacity(0.8),
                            .black
                        ]),
                        startPoint: .top,
                        endPoint: .bottom
                    )
                )
        }
        .frame(maxWidth: .infinity)
        .frame(height: 560)
    }
    
    // MARK: - Conteúdo
    
    private func conteudoAnime(_ anime: Anime) -> some View {
        
        let estaSalvo = BibliotecaService.animeEstaNaBiblioteca(
            anime: anime,
            animesSalvos: animesSalvos
        )
        
        return VStack(spacing: 12) {
            
            Text(anime.title)
                .font(.largeTitle)
                .bold()
                .foregroundStyle(.white)
                .multilineTextAlignment(.center)
                .padding(.horizontal, 20)
            
            HStack(spacing: 12) {
                Image(systemName: "star.fill")
                    .font(.title)
                    .foregroundStyle(.white)
                
                Text(String(format: "%.1f", anime.score ?? 0.0))
                    .font(.title2)
                    .bold()
                    .foregroundStyle(.white)
            }
            .padding(.horizontal, 20)
            .padding(.vertical, 14)
            .background(Color.white.opacity(0.25))
            .clipShape(RoundedRectangle(cornerRadius: 20))
            
            HStack {
                Spacer()
                
                Button(action: {
                    if estaSalvo {
                        BibliotecaService.remover(
                            anime: anime,
                            animesSalvos: animesSalvos,
                            modelContext: modelContext
                        )
                    } else {
                        BibliotecaService.adicionar(
                            anime: anime,
                            modelContext: modelContext
                        )
                    }
                }) {
                    HStack {
                        Image(systemName: estaSalvo ? "bookmark.fill" : "bookmark")
                        
                        Text(estaSalvo ? "Remover da Biblioteca" : "Adicionar na Biblioteca")
                            .font(.system(size: 13, weight: .bold))
                    }
                }
                .padding(.horizontal, 10)
                .padding(.vertical, 5)
                .background(estaSalvo ? Color.red : Color.green)
                .foregroundColor(.white)
                .clipShape(RoundedRectangle(cornerRadius: 20))
            }
            .padding(.horizontal, 25)
            .padding(.vertical, 15)
            
            VStack(alignment: .leading, spacing: 10) {
                Text("Sinopse")
                    .font(.title2)
                    .bold()
                    .foregroundColor(.white)
                
                Text(anime.synopsis ?? "Sem sinopse disponível.")
                    .font(.body)
                    .foregroundColor(.white)
                    .lineLimit(5)
                
                Button("Show more") {
                    mostrarSinopseCompleta = true
                }
                .foregroundStyle(Color.blue)
            }
            .padding(.horizontal, 10)
            .padding(.vertical, 10)
            .background(Color.white.opacity(0.25))
            .clipShape(RoundedRectangle(cornerRadius: 20))
            .padding(.horizontal, 16)
            
            Spacer()
                .frame(height: 80)
        }
        .offset(y: -40)
    }
}

// MARK: - Sheet View

struct SheetView: View {
    
    let titulo: String
    let sinopse: String
    
    var body: some View {
        ZStack {
            Color(red: 17/255, green: 0/255, blue: 26/255)
                .ignoresSafeArea()
            
            ScrollView {
                VStack(alignment: .leading, spacing: 12) {
                    Text(titulo)
                        .font(.title2)
                        .bold()
                        .foregroundColor(.white)
                    
                    Text(sinopse)
                        .font(.body)
                        .foregroundColor(.white)
                }
                .padding()
            }
        }
    }
}

#Preview {
    PaginaAnimeSinopseView(animeId: 569)
        .modelContainer(for: AnimeBiblioteca.self, inMemory: true)
}
