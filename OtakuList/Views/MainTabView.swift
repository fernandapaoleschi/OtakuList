//
//  MainTabView.swift
//  OtakuList
//
//  Created by Fernanda Paoleschi Santos on 20/05/26.
//

import SwiftUI

enum Tabs {
    case home, biblioteca, pesquisa
}

struct MainTabView: View {
    
    @State var selectedTab: Tabs = .home
    
    var body: some View {
        TabView(selection: $selectedTab){
            Tab("Home", systemImage: "tv", value: .home){
                HomeView()
            }
            
            Tab("Biblioteca", systemImage: "books.vertical.fill", value: .biblioteca){
                BibliotecaView()
            }
            Tab("Pesquisa", systemImage: "magnifyingglass", value: .pesquisa){
                PesquisaView()
            }
        }
    }
}

#Preview {
    MainTabView()
}
