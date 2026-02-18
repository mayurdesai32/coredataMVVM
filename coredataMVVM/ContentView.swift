//
//  ContentView.swift
//  coredataMVVM
//
//  Created by mayur desai on 17/02/26.
//

import SwiftUI
import CoreData
import Combine

class CoreDataViewModel: ObservableObject {
    let container: NSPersistentContainer
    @Published var savedEntites: [FruitEntity] = []
    
    init() {
        container = NSPersistentContainer(name: "FruitsContainer")
        container.loadPersistentStores{ (description, error) in
            if let error = error {
                print("error loading core data \(error)")
            }else {
                print("Successfully loaded core data")
            }
            
            
        }
        fetchFruits()
    }
    
    
    
    
    func fetchFruits() {
        let request = NSFetchRequest<FruitEntity>(entityName: "FruitEntity")
        
        do{
            savedEntites = try container.viewContext.fetch(request)
        }catch let error{
            print("error fetching. \(error)" )
        }
        
    }
    
    func addFruit(name: String) {
        let newFruit = FruitEntity(context: container.viewContext)
        newFruit.name = name
        saveData()
    }
    
    func updateFruilt(entity:FruitEntity){
        let currentName = entity.name ?? ""
        
        let newName = currentName + "!"
        
        entity.name = newName
        saveData()
    }
    
    
    
    
    func deleteFruilt(indexSet:IndexSet){
        guard let index = indexSet.first else {return}
        let objectToDelete = self.savedEntites[index]
        
        container.viewContext.delete(objectToDelete)
        saveData()
    }
    
    
    
    
    func saveData() {
       do {
           try container.viewContext.save()
           fetchFruits()
        }catch let error{
           print("Error save data \(error)")
       }
    }
    
    
   
    
}


struct ContentView: View {
    
    @StateObject var vm = CoreDataViewModel()
    @State private var textFieldText: String = ""
    var body: some View {
        NavigationView{
            VStack (spacing:20){
               TextField("Add a fruit", text: $textFieldText)
              
                
                Button(action:{
                    guard !textFieldText.isEmpty else {return}
                    vm.addFruit(name: textFieldText)
                textFieldText = ""
                } , label: {Text("add text")})
                
//                Spacer()
                
                List{
                    ForEach(vm.savedEntites){ entry in
                        Text(entry.name ?? "Unknown").onTapGesture {
                            vm.updateFruilt(entity:entry)
                   
                        }
                        
                    }.onDelete(perform:vm.deleteFruilt)
                    
                }.listStyle(PlainListStyle())
                
                    
            }
            .padding()
        }.navigationTitle("Fruits")
    }
}

#Preview {
    ContentView()
}
