//
//  FormViewDescription.swift
//  Chronoderm
//
//  Created by Nick Baughan on 27/12/2022.
//

import SwiftUI

public struct FormViewDescription: View {
    public init(imageName: String, description: AttributedString) {
        self.imageName = imageName
        self.description = description
    }
    
    var imageName: String
    var description: AttributedString
    public var body: some View {
        VStack {
            Image(systemName: imageName)
                .font(.largeTitle)
                .symbolRenderingMode(.hierarchical)
                .imageScale(.large)
                .foregroundStyle(Color.accentColor)
            Text(description)
                .multilineTextAlignment(.center)
        }
        .frame(maxWidth: .infinity)
    }
}

#Preview {
    FormViewDescription(imageName: "star", description: "Star")
}
