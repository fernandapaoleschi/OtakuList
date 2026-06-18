//
//  HomeView.swift
//  OtakuList
//
//  Created by Fernanda Paoleschi Santos on 26/05/26.
//

import SwiftUI
import SwiftData
import Combine

struct HomeView: View {
    
    @Environment(\.modelContext) private var modelContext
    @Query private var animesSalvos: [AnimeBiblioteca]
    
    @State private var topAnimes: [Anime] = []
    @State private var carregando = false
    @State private var carrosselIndex = 0
    @State private var navegarParaPesquisa = false
    
    private let timer = Timer.publish(every: 4, on: .main, in: .common).autoconnect()
    
    private var animesAssistindo: [AnimeBiblioteca] {
        animesSalvos.filter { $0.statusUsuario == "Assistindo" }
    }
    
    var body: some View {
        NavigationStack {
            ZStack(alignment: .topTrailing) {
                
                Color(red: 17/255, green: 0/255, blue: 26/255)
                    .ignoresSafeArea()
                
                ScrollView(showsIndicators: false) {
                    VStack(alignment: .leading, spacing: 32) {
                        
                        carrossel
                        
                        if !animesAssistindo.isEmpty {
                            secaoBiblioteca(
                                titulo: "Continue assistindo",
                                animes: animesAssistindo
                            )
                        }
                        
                        if !topAnimes.isEmpty {
                            secaoTopAnimes
                        }
                        
                        Spacer().frame(height: 60)
                    }
                }
                
                // Botão de pesquisa
                NavigationLink(destination: PesquisaView()) {
                    Image(systemName: "magnifyingglass")
                        .font(.title2)
                        .bold()
                        .foregroundStyle(.white)
                        .padding(12)
                        .background(Color.white.opacity(0.2))
                        .clipShape(Circle())
                }
                .padding(.top, 8)
                .padding(.trailing, 20)
            }
            .navigationBarHidden(true)
            .task {
                await carregarTopAnimes()
            }
            .onReceive(timer) { _ in
                guard !topAnimes.isEmpty else { return }
                withAnimation(.easeInOut) {
                    carrosselIndex = (carrosselIndex + 1) % min(5, topAnimes.count)
                }
            }
        }
    }
    
    // MARK: - Carrossel
    
    private var carrossel: some View {
        ZStack(alignment: .bottomLeading) {
            
            if !topAnimes.isEmpty {
                let anime = topAnimes[carrosselIndex]
                
                if let urlString = anime.images.jpg.largeImageUrl ?? anime.images.jpg.imageUrl,
                   let url = URL(string: urlString) {
                    AsyncImage(url: url) { phase in
                        switch phase {
                        case .success(let image):
                            image
                                .resizable()
                                .scaledToFill()
                        default:
                            Color(red: 40/255, green: 0/255, blue: 60/255)
                        }
                    }
                    .id(urlString)
                    .transition(.opacity)
                }
                
                // Gradiente
                LinearGradient(
                    colors: [.clear, Color(red: 17/255, green: 0/255, blue: 26/255)],
                    startPoint: .center,
                    endPoint: .bottom
                )
                
                VStack(alignment: .leading, spacing: 12) {
                    Text(anime.title)
                        .font(.largeTitle)
                        .bold()
                        .foregroundStyle(.white)
                        .shadow(radius: 4)
                        .padding(.horizontal, 20)
                    
                    // Indicadores
                    HStack(spacing: 6) {
                        ForEach(0..<min(5, topAnimes.count), id: \.self) { i in
                            Circle()
                                .fill(i == carrosselIndex ? Color.white : Color.white.opacity(0.4))
                                .frame(width: i == carrosselIndex ? 10 : 7,
                                       height: i == carrosselIndex ? 10 : 7)
                                .animation(.easeInOut, value: carrosselIndex)
                        }
                    }
                    .padding(.horizontal, 20)
                    .padding(.bottom, 20)
                }
            } else {
                Color(red: 40/255, green: 0/255, blue: 60/255)
            }
        }
        .frame(maxWidth: .infinity)
        .frame(height: 420)
        .clipped()
    }
    
    // MARK: - Top Animes
    
    private var secaoTopAnimes: some View {
        VStack(alignment: .leading, spacing: 16) {
            Text("Top animes")
                .font(.title)
                .bold()
                .foregroundStyle(.white)
                .padding(.horizontal, 24)
            
            ScrollView(.horizontal, showsIndicators: false) {
                HStack(spacing: 16) {
                    ForEach(topAnimes) { anime in
                        NavigationLink(destination: PaginaAnimeSinopseView(animeId: anime.malId)) {
                            AnimeCardHome(anime: anime)
                        }
                        .buttonStyle(.plain)
                    }
                }
                .padding(.horizontal, 24)
            }
        }
    }
    
    // MARK: - Continue Assistindo
    
    private func secaoBiblioteca(titulo: String, animes: [AnimeBiblioteca]) -> some View {
        VStack(alignment: .leading, spacing: 16) {
            Text(titulo)
                .font(.title)
                .bold()
                .foregroundStyle(.white)
                .padding(.horizontal, 24)
            
            ScrollView(.horizontal, showsIndicators: false) {
                HStack(spacing: 16) {
                    ForEach(animes) { anime in
                        NavigationLink(destination: AnimeBibliotecaDetalhesView(anime: anime)) {
                            AnimeCardBiblioteca(anime: anime)
                                .frame(width: 150)
                                .id(anime.malId)
                        }
                        .buttonStyle(.plain)
                    }
                }
                .padding(.horizontal, 24)
            }
        }
    }
    
    // MARK: - Carregar
    
    private func carregarTopAnimes() async {
        guard topAnimes.isEmpty else { return }
        carregando = true
        do {
            topAnimes = try await AnimeService.shared.buscarTopAnimes()
        } catch {
            print("Erro ao carregar top animes:", error)
        }
        carregando = false
    }
}

// MARK: - Card da Home (Anime da API)

struct AnimeCardHome: View {
    
    let anime: Anime
    @State private var imagemCarregada: Image? = nil
    
    var body: some View {
        VStack(alignment: .leading, spacing: 8) {
            ZStack {
                RoundedRectangle(cornerRadius: 16)
                    .fill(Color.white.opacity(0.15))
                
                if let imagem = imagemCarregada {
                    imagem
                        .resizable()
                        .scaledToFill()
                } else {
                    ProgressView().tint(.white)
                }
            }
            .frame(width: 150, height: 220)
            .clipped()
            .clipShape(RoundedRectangle(cornerRadius: 16))
            
            Text(anime.title)
                .font(.headline)
                .foregroundStyle(.white)
                .lineLimit(2)
                .frame(width: 150, height: 45, alignment: .topLeading)
        }
        .frame(width: 150)
        .task {
            await carregarImagem()
        }
    }
    
    private func carregarImagem() async {
        guard let urlString = anime.images.jpg.largeImageUrl ?? anime.images.jpg.imageUrl,
              let url = URL(string: urlString) else { return }
        
        if let cached = await ImageCache.shared.get(urlString) {
            imagemCarregada = cached
            return
        }
        
        guard let (data, _) = try? await URLSession.shared.data(from: url),
              let uiImage = UIImage(data: data) else { return }
        
        let imagem = Image(uiImage: uiImage)
        await ImageCache.shared.set(urlString, image: imagem)
        imagemCarregada = imagem
    }
}

#Preview {
    HomeView()
}
