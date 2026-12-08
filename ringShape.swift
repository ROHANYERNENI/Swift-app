//
//  ringShape.swift
//  MonsterArchive
//
//  Created by rohan yerneni on 12/8/26.
//


import SwiftUI

struct RingShape: Shape {

    var percent: Double
    let startAngle: Double
    typealias AnimatableData = Double
    var animatableData: Double{
        get{
            return percent
        }
        set {
            percent = newValue
        }
    }

    init(
        percent: Double = 100,
        startAngle: Double = -90
    ) {
        self.percent = percent
        self.startAngle = startAngle
    }

    func path(in rect: CGRect) -> Path {

        let width = rect.width
        let height = rect.height
        

        let center = CGPoint(
            x: rect.midX,
            y: rect.midY
        )

        let radius = min(width, height) / 2

        let endAngle = startAngle + (360 * percent / 100)

        return Path { path in
            path.addArc(
                center: center,
                radius: radius,
                startAngle: Angle(degrees: startAngle),
                endAngle: Angle(degrees: endAngle),
                clockwise: false
            )
        }
    }
}
