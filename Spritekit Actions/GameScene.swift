//
//  GameScene.swift
//  Sprite Actions
//
//  Created by Colin Whiteford on 10/1/25.
//

import SpriteKit
import GameplayKit

class GameScene: SKScene {
    
    var lastUpdateTime: TimeInterval = 0
    var deltaTime: TimeInterval = 0
    var player: Player!
    class Player
    {
        let moveSpeed: CGFloat = 480
        init(texture: SKTexture, position: CGPoint, size: CGSize, scene: SKScene)
        {
            sprite = SKSpriteNode(texture: texture)
            sprite.position = position
            self.desiredPosition = position
            sprite.size = size
            scene.addChild(sprite)
        }
        var lives : Int = 3
        var score : Int = 0
        var desiredPosition = CGPoint()
        var sprite: SKSpriteNode
        func CheckCollision(sprite : SKSpriteNode) -> Bool
        {
            return self.sprite.frame.intersects(sprite.frame)
        }
        func UpdateDesiredPosition(touchLocation: CGPoint)
        {
            desiredPosition = CGPoint(x: touchLocation.x, y: desiredPosition.y)
        }
        func UpdatePlayerPosition(deltaTime: TimeInterval)
        {
            let travelVector = CGPoint(x: desiredPosition.x - sprite.position.x, y: desiredPosition.y - sprite.position.y)
            let length = sqrt(travelVector.x * travelVector.x + travelVector.y * travelVector.y)
            var normalizedTravelVector: CGPoint = CGPoint(x: 0, y: 0)
            if length > 0
            {
                normalizedTravelVector = CGPoint(x: travelVector.x / length, y: travelVector.y / length)
            }
            let movementPoint = CGPoint(x: self.sprite.position.x + (normalizedTravelVector.x * deltaTime * self.moveSpeed), y: self.sprite.position.y + (normalizedTravelVector.y * deltaTime * self.moveSpeed))
            if (sprite.position.x > desiredPosition.x && movementPoint.x < desiredPosition.x) || (sprite.position.x < desiredPosition.x && movementPoint.x > desiredPosition.x) || (sprite.position.y > desiredPosition.y && movementPoint.y < desiredPosition.y) || (sprite.position.y < desiredPosition.y && movementPoint.y > desiredPosition.y)
            {
                sprite.position = desiredPosition
            }
            else
            {
                sprite.position = movementPoint
            }
        }
        func IncrementScore()
        {
            score += 1
        }
        func DecrementLives()
        {
            lives -= 1
        }
    }
    
    class FallingObject
    {
        init(texture: SKTexture, position: CGPoint, size: CGSize, fallAction: SKAction, collisionAction: @escaping() -> Void, missAction: @escaping() -> Void)
        {
            self.collisionAction = collisionAction
            sprite = SKSpriteNode(texture: texture)
            sprite.position = position
            sprite.size = size
            self.fallAction = SKAction.sequence([fallAction, SKAction.run { missAction() }])
        }
        func StartFalling(startPosition: CGPoint, scene : SKScene)
        {
            sprite.position = startPosition
            scene.addChild(sprite)
            sprite.run(fallAction)
        }
        func OnCollision()
        {
            collisionAction()
            sprite.removeAllActions()
            sprite.removeFromParent()
        }
        var sprite: SKSpriteNode
        var fallAction: SKAction
        var collisionAction: () -> Void
    }
    
    var FallingObjects: [FallingObject] = []
    
    //Awake
    override func didMove(to view: SKView)
    {
        backgroundColor = SKColor.black
        player = Player(texture: SKTexture(imageNamed: "zombie1"), position: CGPoint(x: 0, y: 0), size: CGSize(width: 32, height: 32), scene: self)
        FallingObjects.append(FallingObject(texture: SKTexture(imageNamed: "cat"), position: CGPoint(x: 0, y: size.height / 2),size: CGSize(width: 32, height: 32), fallAction: SKAction.moveTo(y: -(size.width / 2) + 16, duration: 2), collisionAction: player.IncrementScore, missAction: player.DecrementLives))
        for i in FallingObjects
        {
            i.StartFalling(startPosition: CGPoint(x: 0, y: (size.width / 2) - 16), scene: self)
        }
    }
    //Update
    override func update(_ currentTime: TimeInterval)
    {
        if lastUpdateTime > 0
        {
            deltaTime = currentTime - lastUpdateTime
        }
        else
        {
            deltaTime = 0
        }
        lastUpdateTime = currentTime
        player.UpdatePlayerPosition(deltaTime: deltaTime)
        for i in FallingObjects {
            if player.CheckCollision(sprite: i.sprite)
            {
                i.OnCollision()
            }
        }
    }
    
    override func touchesBegan(_ touches: Set<UITouch>, with event: UIEvent?)
    {
        guard let touch = touches.first else{return}
        let touchLocation = touch.location(in: self)
        player.UpdateDesiredPosition(touchLocation: touchLocation)

    }


    
}
