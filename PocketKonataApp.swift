import SwiftUI
import UserNotifications
import AVFoundation
import UIKit

@main
struct PocketKonataApp: App {
    @StateObject private var game = KonataGame()
    var body: some Scene {
        WindowGroup { ContentView().environmentObject(game).preferredColorScheme(.dark) }
    }
}

@MainActor final class KonataGame: ObservableObject {
    @Published var coins = UserDefaults.standard.object(forKey:"coins") as? Int ?? 80
    @Published var hunger = UserDefaults.standard.object(forKey:"hunger") as? Double ?? 76
    @Published var cleanliness = UserDefaults.standard.object(forKey:"cleanliness") as? Double ?? 72
    @Published var energy = UserDefaults.standard.object(forKey:"energy") as? Double ?? 84
    @Published var mood = UserDefaults.standard.object(forKey:"mood") as? Double ?? 88
    @Published var talking = false
    @Published var selectedTab = 0
    @Published var message = "Коната ждёт тебя ♡"
    @Published var owned: [String:Int] = UserDefaults.standard.dictionary(forKey:"owned") as? [String:Int] ?? ["Бургер":1,"Кола":0,"Онигири":1]
    private var player: AVAudioPlayer?

    func save() {
        UserDefaults.standard.set(coins,forKey:"coins")
        UserDefaults.standard.set(hunger,forKey:"hunger")
        UserDefaults.standard.set(cleanliness,forKey:"cleanliness")
        UserDefaults.standard.set(energy,forKey:"energy")
        UserDefaults.standard.set(mood,forKey:"mood")
        UserDefaults.standard.set(owned,forKey:"owned")
    }
    func clamp(_ v:Double)->Double { min(100,max(0,v)) }
    func feed(_ food:String) {
        guard (owned[food] ?? 0) > 0 else { message = "Сначала купи \(food) в магазине"; return }
        owned[food,default:0] -= 1
        hunger = clamp(hunger + (food == "Бургер" ? 32 : food == "Кола" ? 10 : 22))
        mood = clamp(mood + 7); message = "Ням! Коната съела \(food) 🍽️"; save()
    }
    func buy(_ food:String) {
        let price = food == "Бургер" ? 20 : food == "Кола" ? 12 : 15
        guard coins >= price else { message = "Не хватает монеток"; return }
        coins -= price; owned[food,default:0] += 1; message = "Куплено: \(food)"; save()
    }
    func shower() { cleanliness = clamp(cleanliness+38); mood = clamp(mood+8); energy=clamp(energy-4); message="Коната чистенькая! 🫧"; save() }
    func sleep() { energy=100; mood=clamp(mood+10); hunger=clamp(hunger-8); message="Сладких снов, Коната 🌙"; save() }
    func play() { coins += 12; mood=clamp(mood+6); energy=clamp(energy-6); message="Мини-игра пройдена! +12 монет"; save() }
    func tapKonata() {
        talking = true; mood=clamp(mood+3); message="Коната: Ня~! 💗"
        if let url=Bundle.main.url(forResource:"konata_voice",withExtension:"mp3") {
            player = try? AVAudioPlayer(contentsOf:url); player?.play()
        }
        DispatchQueue.main.asyncAfter(deadline:.now()+1.8) { self.talking = false }
        save()
    }
    func requestNotifications() {
        UNUserNotificationCenter.current().requestAuthorization(options:[.alert,.sound,.badge]) { granted,_ in
            guard granted else { return }
            self.scheduleReminder(id:"feed",hour:13,minute:0,title:"Коната проголодалась! 🍔",body:"Загляни в Pocket Konata и покорми её.")
            self.scheduleReminder(id:"bath",hour:18,minute:0,title:"Коната хочет в душ! 🚿",body:"Пора искупать Конату.")
            self.scheduleReminder(id:"sleep",hour:21,minute:30,title:"Конате пора спать! 🛏️",body:"Она устала. Уложи Конату спать.")
        }
    }
    private func scheduleReminder(id:String,hour:Int,minute:Int,title:String,body:String) {
        let content=UNMutableNotificationContent(); content.title=title; content.body=body; content.sound = .default
        var date=DateComponents(); date.hour=hour; date.minute=minute
        let trigger=UNCalendarNotificationTrigger(dateMatching:date,repeats:true)
        UNUserNotificationCenter.current().add(UNNotificationRequest(identifier:id,content:content,trigger:trigger))
    }
}

func localImage(_ name:String)->UIImage? {
    guard let path=Bundle.main.path(forResource:name,ofType:nil) else { return nil }
    return UIImage(contentsOfFile:path)
}
struct LocalPicture: View {
    let filename:String
    var body: some View {
        Group {
            if let ui=localImage(filename) { Image(uiImage:ui).resizable().scaledToFit() }
            else { RoundedRectangle(cornerRadius:12).fill(.white.opacity(0.08)).overlay(Image(systemName:"photo").font(.largeTitle)) }
        }
    }
}
struct ContentView: View {
    @EnvironmentObject var game: KonataGame
    var body: some View {
        ZStack {
            LinearGradient(colors:[Color(red:0.10,green:0.09,blue:0.19),Color(red:0.24,green:0.16,blue:0.34),Color(red:0.13,green:0.12,blue:0.24)],startPoint:.topLeading,endPoint:.bottomTrailing).ignoresSafeArea()
            VStack(spacing:12) {
                header
                Group {
                    switch game.selectedTab {
                    case 0: home
                    case 1: care
                    case 2: games
                    case 3: shop
                    default: settings
                    }
                }
                Spacer(minLength:0)
                tabbar
            }.padding(.horizontal,14).padding(.top,8).padding(.bottom,5)
        }.onAppear { game.requestNotifications() }
    }
    var header: some View {
        HStack {
            VStack(alignment:.leading,spacing:2) { Text("Pocket Konata").font(.system(size:25,weight:.black,design:.rounded)); Text("ТВОЯ ВИРТУАЛЬНАЯ КОНАТА").font(.system(size:9,weight:.bold)).tracking(1.5).foregroundStyle(.white.opacity(0.55)) }
            Spacer()
            Label("\(game.coins)",systemImage:"bitcoinsign.circle.fill").font(.headline).padding(10).background(.white.opacity(0.10),in:Capsule())
            Button { game.selectedTab=4 } label: { Image(systemName:"gearshape.fill").font(.title3).padding(11).background(.white.opacity(0.10),in:Circle()) }
        }.foregroundStyle(.white)
    }
    var home: some View {
        VStack(spacing:10) {
            ZStack(alignment:.top) {
                RoundedRectangle(cornerRadius:28).fill(LinearGradient(colors:[Color(red:0.32,green:0.30,blue:0.51),Color(red:0.20,green:0.17,blue:0.32)],startPoint:.top,endPoint:.bottom))
                VStack {
                    HStack { Text("🏠 Комната Конаты").font(.headline); Spacer(); Text("Ур. 1 ⭐").font(.caption.bold()) }.padding(14)
                    Spacer(minLength:0)
                    ZStack {
                        LocalPicture(filename:game.talking ? "KonataTalk.jpg" : "KonataIdle.png")
                    }.frame(maxHeight:350).onTapGesture { game.tapKonata() }
                    Text(game.message).font(.subheadline.bold()).padding(.horizontal,14).padding(.vertical,8).background(.black.opacity(0.22),in:Capsule()).padding(.bottom,12)
                }
            }.frame(maxHeight:.infinity)
            statusGrid
            HStack(spacing:8) {
                careButton("Кормить","fork.knife"){game.selectedTab=1}
                careButton("Душ","shower"){game.shower()}
                careButton("Спать","bed.double.fill"){game.sleep()}
                careButton("Играть","gamecontroller.fill"){game.selectedTab=2}
            }
        }
    }
    var statusGrid: some View {
        LazyVGrid(columns:[GridItem(.flexible()),GridItem(.flexible())],spacing:8) {
            stat("Сытость",value:game.hunger,icon:"fork.knife",color:.orange)
            stat("Чистота",value:game.cleanliness,icon:"drop.fill",color:.cyan)
            stat("Энергия",value:game.energy,icon:"moon.fill",color:.purple)
            stat("Настроение",value:game.mood,icon:"heart.fill",color:.pink)
        }
    }
    func stat(_ name:String,value:Double,icon:String,color:Color)->some View {
        VStack(alignment:.leading,spacing:5) {
            HStack { Label(name,systemImage:icon).font(.caption.bold()); Spacer(); Text("\(Int(value))%").font(.caption.monospacedDigit()) }
            ProgressView(value:value/100).tint(color)
        }.padding(10).background(.white.opacity(0.09),in:RoundedRectangle(cornerRadius:13)).foregroundStyle(.white)
    }
    func careButton(_ title:String,_ icon:String,action:@escaping()->Void)->some View {
        Button(action:action) { VStack(spacing:7){Image(systemName:icon).font(.title2);Text(title).font(.caption.bold())}.frame(maxWidth:.infinity).padding(.vertical,13).background(.white.opacity(0.11),in:RoundedRectangle(cornerRadius:16)).foregroundStyle(.white) }
    }
    var care: some View {
        VStack(alignment:.leading,spacing:14) {
            Text("Уход за Конатой").font(.largeTitle.bold()).foregroundStyle(.white)
            HStack { LocalPicture(filename:"Shower.jpg").frame(width:110,height:140); VStack(alignment:.leading,spacing:10){Text("Время освежиться!").font(.title3.bold());Text("Пузыри, тёплая вода и чистая Коната.").font(.caption).foregroundStyle(.white.opacity(0.7));Button("Искупать 🫧"){game.shower()}.buttonStyle(PinkButton())} }.padding().background(.white.opacity(0.1),in:RoundedRectangle(cornerRadius:20))
            Button { game.sleep() } label:{Label("Уложить спать",systemImage:"bed.double.fill").frame(maxWidth:.infinity)}.buttonStyle(PinkButton())
            Button { game.tapKonata() } label:{Label("Обнять Конату",systemImage:"heart.fill").frame(maxWidth:.infinity)}.buttonStyle(GlassButton())
            Spacer()
        }
    }
    var games: some View {
        VStack(alignment:.leading,spacing:16) {
            Text("Мини-игры").font(.largeTitle.bold()).foregroundStyle(.white)
            gameCard("Тап-тап","Нажми и получи награду","hand.tap.fill",reward:12)
            gameCard("Память","Потренируй внимательность","brain.head.profile",reward:20)
            gameCard("Ритм","Поймай ритм и заработай монеты","music.note",reward:18)
            Spacer()
        }
    }
    func gameCard(_ title:String,_ desc:String,_ icon:String,reward:Int)->some View {
        Button { game.coins += reward; game.play(); game.message="Победа в \(title)! +\(reward) монет"; game.save() } label:{
            HStack { Image(systemName:icon).font(.largeTitle).frame(width:55); VStack(alignment:.leading){Text(title).font(.headline);Text(desc).font(.caption).foregroundStyle(.white.opacity(0.65))};Spacer();Text("+\(reward) 🪙").bold() }.padding().background(.white.opacity(0.1),in:RoundedRectangle(cornerRadius:18)).foregroundStyle(.white)
        }
    }
    var shop: some View {
        VStack(alignment:.leading,spacing:12) {
            Text("Магазин").font(.largeTitle.bold()).foregroundStyle(.white)
            foodCard("Бургер","Burger.jpg",20); foodCard("Кола","Cola.png",12); foodCard("Онигири",nil,15)
            Spacer()
        }
    }
    func foodCard(_ name:String,_ filename:String?,_ price:Int)->some View {
        HStack {
            if let filename { LocalPicture(filename:filename).frame(width:65,height:65) } else { Text("🍙").font(.largeTitle).frame(width:65,height:65) }
            VStack(alignment:.leading){Text(name).font(.headline);Text("В наличии: \(game.owned[name] ?? 0)").font(.caption).foregroundStyle(.white.opacity(0.65))}
            Spacer()
            Button("Купить · \(price) 🪙"){game.buy(name)}.buttonStyle(PinkButton())
            Button("🍽️"){game.feed(name)}.buttonStyle(GlassButton())
        }.padding(9).background(.white.opacity(0.09),in:RoundedRectangle(cornerRadius:16)).foregroundStyle(.white)
    }
    var settings: some View {
        VStack(alignment:.leading,spacing:16) {
            Text("Настройки").font(.largeTitle.bold()).foregroundStyle(.white)
            Button { game.requestNotifications(); game.message="Напоминания запрошены. Разреши их в iOS." } label:{Label("Включить напоминания",systemImage:"bell.badge.fill").frame(maxWidth:.infinity)}.buttonStyle(PinkButton())
            Text("Напоминания: кормление 13:00, душ 18:00, сон 21:30. Разрешение можно изменить в Настройки iPhone → Уведомления → Pocket Konata.").font(.caption).foregroundStyle(.white.opacity(0.65))
            Spacer()
        }
    }
    var tabbar: some View {
        HStack(spacing:4) { tab("Дом","house.fill",0);tab("Уход","heart.fill",1);tab("Игры","gamecontroller.fill",2);tab("Магазин","cart.fill",3);tab("Ещё","ellipsis",4) }
        .padding(7).background(.black.opacity(0.28),in:RoundedRectangle(cornerRadius:20))
    }
    func tab(_ title:String,_ icon:String,_ index:Int)->some View {
        Button { game.selectedTab=index } label:{VStack(spacing:4){Image(systemName:icon);Text(title).font(.system(size:10,weight:.bold))}.foregroundStyle(game.selectedTab==index ? Color.pink : Color.white.opacity(0.65)).frame(maxWidth:.infinity).padding(.vertical,7)}
    }
}
struct PinkButton: ButtonStyle {
    func makeBody(configuration:Configuration)->some View { configuration.label.font(.caption.bold()).padding(.horizontal,12).padding(.vertical,10).background(Color(red:0.82,green:0.35,blue:0.62),in:RoundedRectangle(cornerRadius:13)).foregroundStyle(.white).scaleEffect(configuration.isPressed ? 0.96:1) }
}
struct GlassButton: ButtonStyle {
    func makeBody(configuration:Configuration)->some View { configuration.label.font(.caption.bold()).padding(.horizontal,12).padding(.vertical,10).background(.white.opacity(0.13),in:RoundedRectangle(cornerRadius:13)).foregroundStyle(.white).scaleEffect(configuration.isPressed ? 0.96:1) }
}
