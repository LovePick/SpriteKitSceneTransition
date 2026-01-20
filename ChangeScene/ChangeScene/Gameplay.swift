//
//  Gameplay.swift
//  ChangeScene
//
//  Created by Supapon Pucknavin on 20/1/2569 BE.
//

import SpriteKit

class Gameplay: SKScene {
    enum NodeName: String {
        case hexagonNode = "hex"
        case mainMenu = "mainMenu"
        case map = "map"
        case unowned
    }
    
    private let cameraNode = SKCameraNode()
    
    private var isPanning = false
    private var lastPanPoint: CGPoint = .zero
    
    private var minZoom: CGFloat = 0.5   // ซูมออกสุด (เห็นกว้าง)
    private var maxZoom: CGFloat = 2.5   // ซูมเข้าสุด
    
    
    override func didMove(to view: SKView) {
        print("Inside Gameplay")
        self.backgroundColor = SKColor.green
        setup()
        
        // ตั้งกล้อง
        camera = cameraNode
        addChild(cameraNode)
        cameraNode.position = CGPoint(x: frame.midX, y: frame.midY)
        
        // ติด gesture
        let pan = UIPanGestureRecognizer(target: self, action: #selector(handlePan(_:)))
        let pinch = UIPinchGestureRecognizer(target: self, action: #selector(handlePinch(_:)))
        view.addGestureRecognizer(pan)
        view.addGestureRecognizer(pinch)
    }
    
    override func willMove(from view: SKView) {
        view.gestureRecognizers?.forEach { gr in
            if gr is UIPanGestureRecognizer || gr is UIPinchGestureRecognizer {
                view.removeGestureRecognizer(gr)
            }
        }
    }
    
    
    func setup() {
        let mainMenu = SKSpriteNode(color: UIColor.red.withAlphaComponent(0.8),
                                    size: CGSize(width: 100, height: 40))
        mainMenu.name = NodeName.mainMenu.rawValue
        
        let label = SKLabelNode(fontNamed: "Arial")
        label.text = "Main Menu"
        label.fontColor = .black
        label.verticalAlignmentMode = .center
        label.fontSize = 16.0
        label.zPosition = 100
        mainMenu.addChild(label)
        cameraNode.addChild(mainMenu)
        // แล้วตำแหน่ง mainMenu ต้องอิงกับ "หน้าจอ" (camera space)
        mainMenu.position = CGPoint(x: (-size.width/2) + (mainMenu.frame.width/2) + 10,
                                    y: (size.height/2) - 80)
        
        
        
        let radius = 30.0
        let dx = sqrt(3) * radius
        let dy = 1.5 * radius
        
        let cols = 10.0
        let rows = 10.0
        
        let map = SKSpriteNode(color: UIColor.blue.withAlphaComponent(0.8),
                               size: CGSize(width: cols * dx, height: rows * dy))
        map.name = NodeName.map.rawValue
        map.position = CGPoint(x: self.frame.midX, y: self.frame.midY)
        self.addChild(map)
        
        addHexGrid(rows: Int(rows), cols: Int(cols), radius: radius, toNode: map)
    }
    
    
    override func touchesBegan(_ touches: Set<UITouch>, with event: UIEvent?) {
        
        guard let touch = touches.first else { return }
        let p = touch.location(in: self)
        
        if let menu = cameraNode.childNode(withName: NodeName.mainMenu.rawValue) as? SKSpriteNode,
           menu.contains(cameraNode.convert(p, from: self)) {
            ACTManager.share.transition(formScene: self, toScene: .MainMenu)
            return
        }
        
        if let map = childNode(withName: NodeName.map.rawValue),
           let hex = hexNode(at: p, in: map) {
            print(hex.name ?? "no-name")
            hex.fillColor = randomNiceColor(alpha: 1.0)
        }
    }
    
    @objc private func handlePan(_ gr: UIPanGestureRecognizer) {
        guard let view = self.view else { return }
        
        let location = gr.location(in: view)
        let scenePoint = convertPoint(fromView: location)
        
        switch gr.state {
        case .began:
            isPanning = true
            lastPanPoint = scenePoint
            
        case .changed:
            guard isPanning else { return }
            let delta = CGPoint(x: scenePoint.x - lastPanPoint.x,
                                y: scenePoint.y - lastPanPoint.y)
            
            // ขยับกล้อง "สวนทาง" กับนิ้วเพื่อให้รู้สึกเหมือนลากแผนที่
            cameraNode.position = CGPoint(x: cameraNode.position.x - delta.x,
                                          y: cameraNode.position.y - delta.y)
            
            lastPanPoint = scenePoint
            clampCameraIfNeeded()
            
        default:
            isPanning = false
        }
    }
    
    @objc private func handlePinch(_ gr: UIPinchGestureRecognizer) {
        // ใน SpriteKit: ยิ่ง scale มาก = เห็นกว้างขึ้น (ซูมออก)
        // แต่ UIPinch: scale > 1 = pinch ออก (อยากซูมเข้า)
        // ดังนั้นเราจะ "หาร" เพื่อให้ฟีลตรงกัน
        let newScale = cameraNode.xScale / gr.scale
        let clamped = max(minZoom, min(maxZoom, newScale))
        
        cameraNode.setScale(clamped)
        gr.scale = 1.0
        
        clampCameraIfNeeded()
    }
    
    private func clampCameraIfNeeded() {
        guard let map = childNode(withName: NodeName.map.rawValue) as? SKSpriteNode else { return }
        
        // ขนาดที่กล้องเห็น ณ scale ปัจจุบัน
        let viewW = size.width * cameraNode.xScale
        let viewH = size.height * cameraNode.yScale
        
        let halfW = (viewW / 2)
        let halfH = (viewH / 2)
        
        let minX = map.frame.minX + halfW
        let maxX = map.frame.maxX - halfW
        let minY = map.frame.minY + halfH
        let maxY = map.frame.maxY - halfH
        
        // ถ้า map เล็กกว่าหน้าจอ อาจ min > max ให้ handle ด้วย
        let clampedX: CGFloat
        if minX > maxX {
            clampedX = map.position.x
        } else {
            clampedX = max(minX, min(maxX, cameraNode.position.x))
        }
        
        let clampedY: CGFloat
        if minY > maxY {
            clampedY = map.position.y
        } else {
            clampedY = max(minY, min(maxY, cameraNode.position.y))
        }
        
        cameraNode.position = CGPoint(x: clampedX, y: clampedY)
    }
}

extension Gameplay {
    func hexagonPath(center: CGPoint, radius: CGFloat) -> CGPath {
        let path = CGMutablePath()
        
        for i in 0..<6 {
            let angle = CGFloat(i) * (.pi / 3) - (.pi / 2) // เริ่มด้านบน
            let point = CGPoint(
                x: center.x + cos(angle) * radius,
                y: center.y + sin(angle) * radius
            )
            
            if i == 0 {
                path.move(to: point)
            } else {
                path.addLine(to: point)
            }
        }
        
        path.closeSubpath()
        return path
    }
    
    func randomNiceColor(alpha: CGFloat = 1) -> UIColor {
        UIColor(
            hue: .random(in: 0...1),
            saturation: .random(in: 0.5...1),
            brightness: .random(in: 0.7...1),
            alpha: alpha
        )
    }
    
    func hexCenter(col: Int, row: Int, radius r: CGFloat, origin: CGPoint) -> CGPoint {
        let dx = sqrt(3) * r
        let dy = 1.5 * r
        
        // แถวคู่/คี่เยื้องครึ่งช่อง
        let xOffset = (row % 2 == 0) ? 0 : dx / 2
        
        let x = origin.x + CGFloat(col) * dx + xOffset
        let y = origin.y + CGFloat(row) * dy
        return CGPoint(x: x, y: y)
    }
    
    func addHexGrid(rows: Int, cols: Int, radius r: CGFloat, toNode: SKNode) {
        let origin = CGPoint(x: toNode.frame.width / -2, y: toNode.frame.height / -2) // ปรับจุดเริ่มตามฉากคุณ
        
        for row in 0..<rows {
            for col in 0..<cols {
                let path = hexagonPath(center: .zero, radius: r)
                let node = SKShapeNode(path: path)
                node.fillColor = SKColor.blue.withAlphaComponent(0.5)
                node.strokeColor = .black
                node.name = "\(NodeName.hexagonNode.rawValue)_\(row)_\(col)"
                
                node.position = hexCenter(col: col, row: row, radius: r, origin: origin)
                toNode.addChild(node)
            }
        }
    }
    
    func addSampleHexagon(center: CGPoint, radius: CGFloat) {
        let path = hexagonPath(center: CGPoint.zero, radius: radius)
        let hexagonNode: SKShapeNode = SKShapeNode(path: path)
        hexagonNode.fillColor = SKColor.blue.withAlphaComponent(0.5)
        hexagonNode.name = NodeName.hexagonNode.rawValue
        
        hexagonNode.position = center
        self.addChild(hexagonNode)
    }
    
    func hexNode(at scenePoint: CGPoint, in map: SKNode) -> SKShapeNode? {
        let pInMap = map.convert(scenePoint, from: self)
        
        for n in map.nodes(at: pInMap) {
            guard let shape = n as? SKShapeNode,
                  let name = shape.name,
                  name.hasPrefix("hex_"),
                  let cgPath = shape.path
            else { continue }
            
            let local = shape.convert(pInMap, from: map)
            var t = CGAffineTransform(scaleX: shape.xScale, y: shape.yScale)
            
            if cgPath.contains(local, using: .winding, transform: t) {
                return shape
            }
        }
        return nil
    }
}
