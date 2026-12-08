//
//  ring.swift
//  MonsterArchive
//
//  Created by rohan yerneni on 12/8/26.
//

import SwiftUI

struct Ring:View {
    let lineWidth: CGFloat
    let backgroundcolor : Color
    let forgroundcolor: Color
    let percentage: Double

    var body: some View {
        GeometryReader{
            geometry in
            ZStack{
                //TRack
                RingShape()
                    .stroke(style: StrokeStyle(lineWidth: lineWidth))
                    .fill(backgroundcolor)
                //animation ring
                RingShape(percent: percentage)
                    .stroke(style: StrokeStyle(lineWidth: lineWidth, lineCap: .round))
                    .fill(forgroundcolor)
            }
            .animation(
                .easeInOut(duration: 1.5),
                                value: percentage
                            )
        }
    }
}
