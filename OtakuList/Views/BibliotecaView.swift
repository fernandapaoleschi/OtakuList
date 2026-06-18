import SwiftUI
import SwiftData

struct BibliotecaView: View {
    
    @Query(sort: \AnimeBiblioteca.dataAdicionado, order: .reverse)
    private var animesSalvos: [AnimeBiblioteca]
    
    private var animesAssistindo: [AnimeBiblioteca] {
        animesSalvos.filter { $0.statusUsuario == "Assistindo" }
    }
    
    private var animesPausados: [AnimeBiblioteca] {
        animesSalvos.filter { $0.statusUsuario == "Pausado" }
    }
    
    private var animesAbandonados: [AnimeBiblioteca] {
        animesSalvos.filter { $0.statusUsuario == "Abandonado" }
    }
    
    var body: some View {
        NavigationStack {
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
                
                if animesSalvos.isEmpty {
                    Text("Sua biblioteca está vazia")
                        .foregroundStyle(.white.opacity(0.8))
                } else {
                    ScrollView {
                        VStack(alignment: .leading, spacing: 36) {
                            secaoBiblioteca(titulo: "Assistindo", animes: animesAssistindo)
                            secaoBiblioteca(titulo: "Pausado", animes: animesPausados)
                            secaoBiblioteca(titulo: "Abandonado", animes: animesAbandonados)
                        }
                        .padding(.top, 30)
                        .padding(.bottom, 40)
                    }
                }
            }
            .navigationTitle("Biblioteca")
            .navigationBarTitleDisplayMode(.large)
            .toolbarColorScheme(.dark, for: .navigationBar)
        }
    }
    
    private func secaoBiblioteca(titulo: String, animes: [AnimeBiblioteca]) -> some View {
        VStack(alignment: .leading, spacing: 16) {
            
            HStack(spacing: 8) {
                Text(titulo)
                    .font(.title)
                    .bold()
                    .foregroundStyle(.white)
                
                Image(systemName: "chevron.right")
                    .font(.title3)
                    .bold()
                    .foregroundStyle(.white)
            }
            .padding(.horizontal, 24)
            
            if animes.isEmpty {
                Text("Nenhum anime aqui ainda")
                    .foregroundStyle(.white.opacity(0.6))
                    .padding(.horizontal, 24)
            } else {
                ScrollView(.horizontal, showsIndicators: false) {
                    HStack(spacing: 16) {
                        ForEach(animes) { anime in
                            NavigationLink {
                                AnimeBibliotecaDetalhesView(anime: anime)
                            } label: {
                                AnimeCardBiblioteca(anime: anime)
                                    .frame(width: 150)
                                    .id(anime.largeImageUrl ?? anime.imageUrl ?? "\(anime.malId)")
                            }
                        }
                            .buttonStyle(.plain)
                        }
                    }
                    .padding(.horizontal, 24)
                }
            }
        }
    }

struct AnimeCardBiblioteca: View {

    @Bindable var anime: AnimeBiblioteca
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
                    imagemFallback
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
        .task(id: anime.malId) {
            await carregarImagem()
        }
    }

    private var imagemFallback: some View {
        VStack(spacing: 8) {
            Image(systemName: "photo").font(.largeTitle)
            Text("Sem imagem").font(.caption)
        }
        .foregroundStyle(.white.opacity(0.6))
    }

    private func carregarImagem() async {
        guard let urlString = anime.largeImageUrl ?? anime.imageUrl,
              let url = URL(string: urlString) else { return }

        // Verifica cache primeiro
        if let cached = await ImageCache.shared.get(urlString) {
            imagemCarregada = cached
            return
        }

        // Baixa e armazena no cache
        guard let (data, _) = try? await URLSession.shared.data(from: url),
              let uiImage = UIImage(data: data) else { return }

        let imagem = Image(uiImage: uiImage)
        await ImageCache.shared.set(urlString, image: imagem)
        imagemCarregada = imagem
    }
}
actor ImageCache {
    static let shared = ImageCache()
    private var cache: [String: Image] = [:]

    func get(_ url: String) -> Image? {
        cache[url]
    }

    func set(_ url: String, image: Image) {
        cache[url] = image
    }
}

#Preview {
    BibliotecaView()
        .modelContainer(for: AnimeBiblioteca.self, inMemory: true)
}
