//
//  ContentView.swift
//  CPUndRAM
//
//  Created by Anıl Aygün on 2.10.2025.
//

import SwiftUI

struct ContentView: View {
      var body: some View {
            VStack(spacing:16){
                  Text("CPU and RAM Usage")
                        .font(.headline)
                  VStack(alignment: .leading,spacing: 12){
                        HStack {
                              Image(systemName: "cpu")
                                    .foregroundColor(.blue)
                              Text("CPU Usage:")
                              Spacer()
                              Text("---%")
                                    .fontWeight(.semibold)
                        }
                                        
                        HStack {
                              Image(systemName: "memorychip")
                                    .foregroundColor(.purple)
                              Text("RAM Usage:")
                              Spacer()
                              Text("--- GB")
                                    .fontWeight(.semibold)
                        }
                  }
                  .padding()
                  .background(Color.gray.opacity(0.1))
                  .cornerRadius(8)
                        
                  Divider()
                  Button("Quit") {
                        NSApplication.shared.terminate(nil)
                  }
            }
            .padding()
      }
}

#Preview {
    ContentView()
}
