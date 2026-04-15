// MOHAMMAD RAYYAN ALI
// @mohammadrayyanali1
// GROQ LITE
// THIS PROGRAM IS BASED ON llama-3.3-70b-versatile
// PLACE YOUR API


import SwiftUI

// MARK: - 1. Simplified Models
struct Msg: Codable, Identifiable {
    var id = UUID()
    var role: String
    var content: String
}

struct GroqRes: Codable {
    struct Choice: Codable {
        struct Content: Codable { let content: String }
        let message: Content
    }
    let choices: [Choice]
}

// MARK: - 2. Logic (View Model)
@MainActor
class ChatVM: ObservableObject {
    @Published var list: [Msg] = []
    @Published var isTyping = false
    
    // PASTE YOUR KEY HERE
    let apiKey = "PLACE YOUR API HERE" 
    
    func send(_ text: String) async {
        let userMsg = Msg(role: "user", content: text)
        list.append(userMsg)
        isTyping = true
        
        guard let url = URL(string: "https://api.groq.com/openai/v1/chat/completions") else { return }
        
        var req = URLRequest(url: url)
        req.httpMethod = "POST"
        
        let cleanKey = apiKey.trimmingCharacters(in: .whitespacesAndNewlines)
        req.setValue("Bearer \(cleanKey)", forHTTPHeaderField: "Authorization")
        req.setValue("application/json", forHTTPHeaderField: "Content-Type")
        
        let body: [String: Any] = [
            "model": "llama-3.3-70b-versatile",
            "messages": list.map { ["role": $0.role, "content": $0.content] }
        ]
        
        req.httpBody = try? JSONSerialization.data(withJSONObject: body)
        
        do {
            let (data, response) = try await URLSession.shared.data(for: req)
            
            if let httpResponse = response as? HTTPURLResponse, httpResponse.statusCode != 200 {
                if let errorMsg = String(data: data, encoding: .utf8) {
                    print("GROQ ERROR \(httpResponse.statusCode): \(errorMsg)")
                }
                isTyping = false
                return
            }
            
            let res = try JSONDecoder().decode(GroqRes.self, from: data)
            if let reply = res.choices.first?.message.content {
                withAnimation {
                    list.append(Msg(role: "assistant", content: reply))
                }
            }
        } catch {
            print("System Error: \(error.localizedDescription)")
        }
        isTyping = false
    }
}

// MARK: - 3. UI (Main View)
struct ContentView: View {
    @StateObject var vm = ChatVM()
    @State var input = ""
    
    var body: some View {
        NavigationStack {
            VStack(spacing: 0) {
                // Chat List
                ScrollViewReader { proxy in
                    ScrollView {
                        VStack(spacing: 16) {
                            ForEach(vm.list) { m in
                                BubbleView(m: m)
                            }
                            if vm.isTyping {
                                ProgressView()
                                    .padding()
                            }
                        }
                        .padding()
                    }
                    .onChange(of: vm.list.count) { _ in
                        withAnimation { proxy.scrollTo(vm.list.last?.id, anchor: .bottom) }
                    }
                }
                
                // Input Bar
                HStack(alignment: .bottom) {
                    TextField("Ask me anything...", text: $input, axis: .vertical)
                        .padding(12)
                        .background(.ultraThinMaterial)
                        .cornerRadius(20)
                        .overlay(RoundedRectangle(cornerRadius: 20).stroke(Color.gray.opacity(0.2)))
                    
                    Button {
                        let t = input
                        input = ""
                        Task { await vm.send(t) }
                    } label: {
                        Image(systemName: "sparkles")
                            .font(.title3.bold())
                            .foregroundColor(.white)
                            .padding(12)
                            .background(LinearGradient(colors: [.blue, .purple], startPoint: .top, endPoint: .bottom))
                            .clipShape(Circle())
                    }
                    .disabled(input.isEmpty || vm.isTyping)
                }
                .padding()
                .background(.bar)
            }
            .navigationTitle("Groq Lite")
            .navigationBarTitleDisplayMode(.inline)
        }
    }
}

struct BubbleView: View {
    let m: Msg
    var isUser: Bool { m.role == "user" }
    
    var body: some View {
        HStack {
            if isUser { Spacer() }
            Text(m.content)
                .padding(14)
                .background(isUser ? Color.blue : Color(.secondarySystemGroupedBackground))
                .foregroundColor(isUser ? .white : .primary)
                .cornerRadius(18)
                .shadow(color: .black.opacity(0.05), radius: 5, x: 0, y: 2)
            if !isUser { Spacer() }
        }
        .id(m.id)
    }
}
