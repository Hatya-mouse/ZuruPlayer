//
//  VideoPlayerController.swift
//  TinyPlayer
//
//  Created by shuntaro on 2022/02/10.
//

import Cocoa
import AVKit

class VideoPlayerController: NSViewController {
    
    @IBOutlet weak var videoPlayer: AVPlayerView!
    @IBOutlet weak var tableView: NSTableView!
    @IBOutlet weak var path: NSPathControl!
    @IBOutlet weak var isWatched: NSButton!
    @IBOutlet weak var lastButton: NSButton!
    
    var files = [String]()
    var directory = ""
    var player: AVPlayer!
    var row = -1
    var buttonColor: NSColor!

    override func viewDidLoad() {
        super.viewDidLoad()
        // Do view setup here.
    }
    
    func appearController() {
        let moviesDirectory = NSSearchPathForDirectoriesInDomains(.moviesDirectory, .userDomainMask, true)
        if moviesDirectory.count > 0 {
            directory = moviesDirectory[0]
        }
        files = getFileList(for: directory)
        path.url = URL(fileURLWithPath: directory)
        let path = Bundle.main.path(forResource: "sample", ofType: "mp4")!
        player = AVPlayer(url: URL(fileURLWithPath: path))
        videoPlayer.player = player
        videoPlayer.isHidden = true
        
        buttonColor = isWatched.bezelColor
        
        if UserDefaults.standard.string(forKey: "lastFolder") == nil {
            lastButton.isEnabled = false;
        } else {
            lastButton.isEnabled = true;
        }
    }
    
    @IBAction func open(_ sender: Any) {
        let panel = NSOpenPanel()
        panel.canChooseFiles = false
        panel.canChooseDirectories = true
        panel.directoryURL = URL(fileURLWithPath: directory)
        panel.allowsMultipleSelection = false
        panel.message = "開くフォルダを選択してください"
        _ = panel.runModal()
        if let url = panel.url {
            self.directory = url.path
            self.files = self.getFileList(for: self.directory)
            self.path.url = URL(fileURLWithPath: self.directory)
            self.tableView.reloadData()
            print(url.path)
            UserDefaults.standard.set(directory, forKey: "lastFolder")
            if UserDefaults.standard.string(forKey: "lastFolder") == nil {
                lastButton.isEnabled = false;
            } else {
                lastButton.isEnabled = true;
            }
        } else {
            print("つまんねえの")
        }
    }
    
    @IBAction func lastFolder(_ sender: Any) {
        if let last = UserDefaults.standard.string(forKey: "lastFolder") {
            directory = last
            files = getFileList(for: directory)
            path.url = URL(fileURLWithPath: directory)
            tableView.reloadData()
            print(last)
        }
    }
    
    @IBAction func watched(_ sender: Any) {
        if row >= 0 {
            if var watched = UserDefaults.standard.stringArray(forKey: "watched") {
                let item = files[row]
                let path = "\(directory)/\(item)"
                if watched.contains(path) {
                    if let index = watched.firstIndex(of: path) {
                        watched.remove(at: index)
                    }
                    isWatched.bezelColor = buttonColor
                } else {
                    watched.append(path)
                    isWatched.bezelColor = .systemOrange
                }
                UserDefaults.standard.set(watched, forKey: "watched")
                print("watched: \(path)")
            } else {
                var watched = [String]()
                let item = files[row]
                let path = "\(directory)/\(item)"
                if watched.contains(path) {
                    if let index = watched.firstIndex(of: path) {
                        watched.remove(at: index)
                    }
                    isWatched.bezelColor = buttonColor
                } else {
                    watched.append(path)
                    isWatched.bezelColor = .systemOrange
                }
                UserDefaults.standard.set(watched, forKey: "watched")
                print("watched: \(path) (nil)")
            }
            tableView.reloadData()
        }
    }
    
    @IBAction func openFolder(_ sender: Any) {
        _ = NSWorkspace.shared.open(URL(fileURLWithPath: directory))
    }
}

extension VideoPlayerController: NSTableViewDelegate, NSTableViewDataSource {
    func numberOfRows(in tableView: NSTableView) -> Int {
        return files.count
    }
    
    func tableView(_ tableView: NSTableView, objectValueFor tableColumn: NSTableColumn?, row: Int) -> Any? {
        var data = files[row]
        if let watched = UserDefaults.standard.stringArray(forKey: "watched") {
            if watched.contains("\(directory)/\(files[row])") {
                data = "👀 " + files[row]
                print("iswatched" + data)
            }
        }
        return data
    }
    
    func tableViewSelectionDidChange(_ notification: Notification) {
        print(tableView.selectedRow)
        if tableView.selectedRow < files.count && tableView.selectedRow > -1 {
            let fileName = files[tableView.selectedRow]
            row = tableView.selectedRow
            print(fileName)
            let directoryURL = URL(fileURLWithPath: directory)
            let url = directoryURL.appendingPathComponent(fileName)
            let item = AVPlayerItem(asset: AVAsset(url: url))
            videoPlayer.isHidden = false
            videoPlayer.player?.replaceCurrentItem(with: item)
            if let watched = UserDefaults.standard.stringArray(forKey: "watched") {
                let item = files[row]
                let path = "\(directory)/\(item)"
                if watched.contains(path) {
                    isWatched.bezelColor = .systemOrange
                } else {
                    isWatched.bezelColor = buttonColor
                }
            }
        }
    }
}

extension VideoPlayerController {
    func getFileList(for path: String) -> [String] {
        let fileManager = FileManager.default
        var files = [String]()
        do {
            files = try fileManager.contentsOfDirectory(atPath: path)
        } catch {
            print("[getFileList(for:)] throw Error: \(error)")
            return files
        }
        return files
    }
}
