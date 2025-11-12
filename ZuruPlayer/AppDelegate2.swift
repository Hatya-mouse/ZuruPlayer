//
//  AppDelegate.swift
//  TinyPlayer
//
//  Created by shuntaro on 2022/02/10.
//

import Cocoa

@main
class AppDelegate: NSObject, NSApplicationDelegate {
    
    var statusItem = NSStatusBar.system.statusItem(withLength: NSStatusItem.variableLength)
    private var popover: PopoverResize!
    var webWindow: VideoPlayerController!
    
    var isFirst = true
    
    override init() {
        super.init()
        let min = NSSize(width: 350, height: 150)
        let max = NSSize(width: 1350, height: 800)
        popover = PopoverResize(min: min, max: max)
        //popover = NSPopover()
    }

    func applicationDidFinishLaunching(_ aNotification: Notification) {
        // Insert code here to initialize your application
        /*let min = NSSize(width: 350, height: 150)
        let max = NSSize(width: 1350, height: 800)
        popover = PopoverResize(min: min, max: max)*/
        //popover = NSPopover()
        
        statusItem.button?.title = "P"
        statusItem.button?.action = #selector(AppDelegate.togglePopover(_:))

        webWindow = VideoPlayerController(nibName: "VideoPlayerController", bundle: nil)
        popover.setContentViewController(webWindow)
        //popover.contentViewController = webWindow
        popover.animates = true
        
        popover.resized { (size: NSSize) in
            print("Popover resized: \(size)")
        }
    }
    
    @objc func togglePopover(_ sender: Any) {
        if popover.isShown {
            closePopover(sender)
        } else {
            showPopover(sender)
        }
    }

    func showPopover(_ sender: Any) {
        if let button = statusItem.button {
            print("showPopover: \(popover)")
            popover.show(relativeTo: button.bounds, of: button, preferredEdge: NSRectEdge.minY)
            if isFirst {
                webWindow.appearController()
                isFirst = false
            }
        }
    }

    func closePopover(_ sender: Any) {
        print("closePopover")
        popover.performClose(sender)
    }

    func applicationWillTerminate(_ aNotification: Notification) {
        // Insert code here to tear down your application
    }


}

