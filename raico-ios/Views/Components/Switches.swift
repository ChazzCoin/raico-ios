//
//  Switches.swift
//  CM Transportation
//
//  Created by Charles Romeo on 4/21/24.
//

import Foundation
import SwiftUI

public struct SwitchNaDropIn: View {
    @Binding public var status: Bool
    @State public var isEnabled: Bool
    
    public var on: String = "ON"
    public var off: String = "N/A"
    
    public init(status: Binding<Bool>, isEnabled: Bool = true) {
        self._status = status
        self.isEnabled = isEnabled
    }
    
    public init(_ on: String, _ off: String, status: Binding<Bool>, isEnabled: Bool = true) {
        self.on = on
        self.off = off
        self._status = status
        self.isEnabled = isEnabled
    }
    
    public var body: some View {
        HStack {
            Button(on) {
                if isEnabled { withAnimation { status = true } }
            }
            .buttonStyle(.bordered)
            .tint(status == true ? .green : .gray)
            
            Button(off) {
                if isEnabled { withAnimation { status = false }}
            }
            .buttonStyle(.bordered)
            .tint(status == false ? .red : .gray)
        }
    }
}
public struct SwitchOnOffDropIn: View {
    @Binding public var status: Bool
    @State public var isEnabled: Bool
    
    public var on: String = "ON"
    public var off: String = "OFF"
    
    public init(status: Binding<Bool>, isEnabled: Bool = true) {
        self._status = status
        self.isEnabled = isEnabled
    }
    
    public init(_ on: String, _ off: String, status: Binding<Bool>, isEnabled: Bool = true) {
        self.on = on
        self.off = off
        self._status = status
        self.isEnabled = isEnabled
    }
    
    public var body: some View {
        HStack {
            Button(on) {
                if isEnabled { withAnimation { status = true } }
            }
            .buttonStyle(.bordered)
            .tint(status == true ? .green : .gray)
            
            Button(off) {
                if isEnabled { withAnimation { status = false }}
            }
            .buttonStyle(.bordered)
            .tint(status == false ? .red : .gray)
        }
    }
}
public struct SwitchOnOff: View {
    public var title: String
    @Binding public var status: Bool
    @State public var isEnabled: Bool
    
    public var on: String = "ON"
    public var off: String = "OFF"
    
    public init(title: String, status: Binding<Bool>, isEnabled: Bool = true) {
        self.title = title
        self._status = status
        self.isEnabled = isEnabled
    }
    
    public init(_ on: String, _ off: String, title: String, status: Binding<Bool>, isEnabled: Bool = true) {
        self.on = on
        self.off = off
        self.title = title
        self._status = status
        self.isEnabled = isEnabled
    }
    
    public var body: some View {
        HStack {
            Text(title)
                .font(.headline)
                .foregroundColor(.blue)
            Spacer()
            Button(on) {
                if isEnabled { withAnimation { status = true } }
            }
            .buttonStyle(.bordered)
            .tint(status == true ? .green : .gray)
            
            Button(off) {
                if isEnabled { withAnimation { status = false }}
            }
            .buttonStyle(.bordered)
            .tint(status == false ? .red : .gray)
        }
    }
}

public struct SwitchOnOffGreen: View {
    public var title: String
    @Binding public var status: Bool
    @Binding public var isEnabled: Bool
    
    public var on: String = "ON"
    public var off: String = "OFF"
    
    public init(title: String, status: Binding<Bool>, isEnabled: Binding<Bool> = .constant(true)) {
        self.title = title
        self._status = status
        self._isEnabled = isEnabled
    }
    
    public init(_ on: String, _ off: String, title: String, status: Binding<Bool>, isEnabled: Binding<Bool> = .constant(true)) {
        self.on = on
        self.off = off
        self.title = title
        self._status = status
        self._isEnabled = isEnabled
    }
    
    public var body: some View {
        HStack {
            Text(title)
                .font(.headline)
                .foregroundColor(.blue)
            Spacer()
            Button(on) {
                if isEnabled { status.toggle() }
            }
            .buttonStyle(.bordered)
            .tint(status == true ? .green : .gray)
            
            Button(off) {
                if isEnabled { status.toggle() }
            }
            .buttonStyle(.bordered)
            .tint(status == false ? .green : .gray)
        }
    }
}

public struct Switch2OptionsGreenRed: View {
    @Binding public var status: String
    @Binding public var isEnabled: Bool
    
    public var option1: String = "ON"
    public var option2: String = "OFF"
    
    
    public init(_ option1: String, _ option2: String, status: Binding<String>, isEnabled: Binding<Bool> = .constant(true)) {
        self.option1 = option1
        self.option2 = option2
        self._status = status
        self._isEnabled = isEnabled
    }
    
    public var body: some View {
        HStack {
            
            Button(option1) { if isEnabled { withAnimation { status = "1" } } }
            .buttonStyle(.bordered)
            .tint(status == "1" ? .green : .gray)
            
            Button(option2) { if isEnabled { withAnimation { status = "2"} } }
            .buttonStyle(.bordered)
            .tint(status == "2" ? .red : .gray)
            
        }
    }
}

public struct Switch2Options: View {
    @Binding public var status: String
    @Binding public var isEnabled: Bool
    
    public var option1: String = "ON"
    public var option2: String = "OFF"
    
    
    public init(_ option1: String, _ option2: String, status: Binding<String>, isEnabled: Binding<Bool> = .constant(true)) {
        self.option1 = option1
        self.option2 = option2
        self._status = status
        self._isEnabled = isEnabled
    }
    
    public var body: some View {
        HStack {
            
            Button(option1) { if isEnabled { withAnimation { status = "1" } } }
            .buttonStyle(.bordered)
            .tint(status == "1" ? .green : .gray)
            
            Button(option2) { if isEnabled { withAnimation { status = "2"} } }
            .buttonStyle(.bordered)
            .tint(status == "2" ? .green : .gray)
            
        }
    }
}

public struct Switch3Options: View {
    @Binding public var status: String
    @Binding public var isEnabled: Bool
    
    public var option1: String = "ON"
    public var option2: String = "OFF"
    public var option3: String = "N/A"
    
    public init(_ option1: String, _ option2: String,  _ option3: String, status: Binding<String>, isEnabled: Binding<Bool> = .constant(true)) {
        self.option1 = option1
        self.option2 = option2
        self.option3 = option3
        self._status = status
        self._isEnabled = isEnabled
    }
    
    public var body: some View {
        HStack {
            
            Button(option1) { if isEnabled { withAnimation { status = "1" } } }
            .buttonStyle(.bordered)
            .tint(status == "1" ? .green : .gray)
            
            Button(option2) { if isEnabled { withAnimation { status = "2"} } }
            .buttonStyle(.bordered)
            .tint(status == "2" ? .green : .gray)
            
            Button(option3) { if isEnabled { withAnimation { status = "3" } } }
            .buttonStyle(.bordered)
            .tint(status == "3" ? .green : .gray)
            
        }
    }
}
