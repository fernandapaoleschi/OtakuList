//
//  PesquisaView.swift
//  OtakuList
//
//  Created by Fernanda Paoleschi Santos on 22/05/26.
//

import SwiftUI

struct PesquisaView: View {
    
    @StateObject private var viewModel = AnimeViewModel()
    @State private var textoPesquisa: String = ""
    
    private let colunas = [
        GridItem(.flexible()),
        GridItem(.flexible())
    ]
    
    var body: some View {
        NavigationStack {
            ZStack {
                Color(red: 17/255, green: 0/255, blue: 26/255)
                    .ignoresSafeArea()
                
                if viewModel.carregando {
                    ProgressView()
                        .tint(.white)
                } else if viewModel.animesPesquisados.isEmpty {
                    Text("Pesquise por um anime")
                        .foregroundStyle(.white.opacity(0.8))
                } else {
                    ScrollView {
                        LazyVGrid(columns: colunas, spacing: 20) {
                            ForEach(viewModel.animesPesquisados) { anime in NavigationLink{
                                PaginaAnimeSinopseView(animeId: anime.id)
                            } label: {
                                AnimeCardSimples(anime: anime)
                            }
                            }
                        }
                        .padding()
                    }
                }
            }
            .navigationTitle("Pesquisar")
            .searchable(
                text: $textoPesquisa,
                prompt: "Digite o nome do anime"
            )
            .onSubmit(of: .search) {
                Task {
                    await viewModel.pesquisarAnimes(nome: textoPesquisa)
                }
            }
        }
    }
}

struct AnimeCardSimples: View {
    
    let anime: Anime
    
    var body: some View {
        VStack(alignment: .leading, spacing: 8) {
            
            ZStack {
                RoundedRectangle(cornerRadius: 16)
                    .fill(Color.white.opacity(0.15))
                
                if let imageUrl = anime.images.jpg.imageUrl,
                   let url = URL(string: imageUrl) {
                    
                    AsyncImage(url: url) { image in
                        image
                            .resizable()
                            .scaledToFill()
                    } placeholder: {
                        ProgressView()
                            .tint(.white)
                    }
                }
            }
            .frame(height: 220)
            .frame(maxWidth: .infinity)
            .clipShape(RoundedRectangle(cornerRadius: 16))
            
            Text(anime.title)
                .font(.headline)
                .foregroundStyle(.white)
                .lineLimit(2)
                .frame(height: 45, alignment: .top)
        }
        .frame(maxWidth: .infinity)
    }
}

#Preview {
    PesquisaView()
}
