//
//  PetSwiftUI.swift
//  Murmur
//
//  Created by cleopatra on 2023/9/3.
//

import SwiftUI
import ActivityKit

@available(iOS 16.1, *)
struct PetSwiftUI: View {
    @State var currentID: String = ""
    
    init() {
            // 在视图初始化时调用addLiveActivity函数
            addLiveActivity()
        }
    
    var body: some View {
        VStack {
            Color.cyan
//            Text("Hello, World!")
//                .foregroundColor(Color.white)
            Button("Start Activity"){
                addLiveActivity()
            }
            .padding(.top)
            
            Button("Cancel Activity"){
                removeActivity()
            }
            .padding(.top)
        }
    }
    
    
    func addLiveActivity(){
        let orderAttributes = PetStatusWidgetAttributes(name: "")
        let intialContentState = PetStatusWidgetAttributes.ContentState()
        
        do{
            let activity = try Activity<PetStatusWidgetAttributes>.request(attributes: orderAttributes, contentState: intialContentState, pushType: nil)
            currentID = activity.id
            print("Activity Added Successfully. id: \(activity.id)")
        }catch{
            print(error.localizedDescription)
        }
        
    }

    func removeActivity() {
        if let activity = Activity.activities.first(where: { (activity: Activity<PetStatusWidgetAttributes>) in
            activity.id == currentID
        }){
            DispatchQueue.main.asyncAfter(deadline: .now() + 2) {
                Task{
                    await activity.end(using: activity.contentState, dismissalPolicy: .immediate)
            }
            }
    }
    }
    
    
}

struct PetSwiftUI_Previews: PreviewProvider {
    static var previews: some View {
        PetSwiftUI()
    }
}
