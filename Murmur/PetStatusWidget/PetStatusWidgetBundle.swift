//
//  PetStatusWidgetBundle.swift
//  PetStatusWidget
//
//  Created by cleopatra on 2023/9/3.
//

import WidgetKit
import SwiftUI

@main
struct PetStatusWidgetBundle: WidgetBundle {
    var body: some Widget {
        PetStatusWidget()
        PetStatusWidgetLiveActivity()
    }
}
