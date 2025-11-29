//
//  ViewController.swift
//  BlockGame
//
//  Created by Kiryl on 29.11.25.
//
import UIKit

class ViewController: UIViewController {
    
    let gameView = UIImageView()
    var playerCar = UIImageView()
    var obstacles: [UIImageView] = []
    var obstacleTimer: Timer?
    var gameTimer: Timer?
    var leftButton: UIButton!
    var rightButton: UIButton!
    var obstacleSpeed: CGFloat = 2
    var gameTime: TimeInterval = 0
    var lastSpeedIncrease: TimeInterval = 0
    var isGameOver = false
    var isGamePaused = true
    var startButton: UIButton!
    var scoreLabel: UILabel!
    var score: Int = 0
    
    override func viewDidLoad() {
        super.viewDidLoad()
        
        gameView.frame = view.bounds
        gameView.image = UIImage(named: "road")
        gameView.backgroundColor = UIColor.clear
        view.addSubview(gameView)
        
        setupPlayerCar()
        setupButtons()
        setupStartButton()
        setupScoreLabel()

    }
    
    private func setupPlayerCar() {
        playerCar = UIImageView()
        
        let carSize: CGFloat = 100
        playerCar.frame = CGRect(x: 0, y: 0, width: carSize, height: carSize)
        let screenWidth = view.bounds.width
        let screenHeight = view.bounds.height
        playerCar.center.x = screenWidth / 2
        let bottomOffset: CGFloat = 200
        playerCar.center.y = screenHeight - bottomOffset
        playerCar.image = UIImage(named: "playerCar")
        playerCar.backgroundColor = UIColor.clear
        playerCar.contentMode = .scaleAspectFit
        playerCar.layer.zPosition = 100
        gameView.addSubview(playerCar)
    }
    
    private func createObstacle() {
        let obstacle = UIImageView()
        let obstacleSize: CGFloat = 50
        obstacle.frame = CGRect(x: 0, y: 0, width: obstacleSize, height: obstacleSize)
        let screenWidth = view.bounds.width
        let randomX = CGFloat.random(in: obstacleSize/2...(screenWidth - obstacleSize/2))
        obstacle.center.x = randomX
        obstacle.center.y = -obstacleSize
        obstacle.image = UIImage(named: "obstacle")
        obstacle.backgroundColor = UIColor.clear
        obstacle.contentMode = .scaleAspectFit
        obstacle.layer.zPosition = 50
        obstacles.append(obstacle)
        gameView.addSubview(obstacle)
        
    }
    
    private func startObstacleTimer() {
        func scheduleNextObstacle() {
            let randomInterval = Double.random(in: 0.7...1.5)
            obstacleTimer = Timer.scheduledTimer(withTimeInterval: randomInterval, repeats: false) { [weak self] _ in
                self?.createObstacle()
                scheduleNextObstacle()
            }
        }
        scheduleNextObstacle()
    }
    
    private func setupButtons() {
        leftButton = UIButton(type: .system)
        leftButton.setTitle("←", for: .normal)
        leftButton.frame = CGRect(x: 50, y: view.bounds.height - 100, width: 100, height: 40)
        leftButton.layer.cornerRadius = 10
        leftButton.backgroundColor = UIColor.systemBlue
        leftButton.setTitleColor(.white, for: .normal)
        leftButton.addTarget(self, action: #selector(moveLeft), for: .touchUpInside)
        view.addSubview(leftButton)
        
        rightButton = UIButton(type: .system)
        rightButton.setTitle("→", for: .normal)
        rightButton.frame = CGRect(x: view.bounds.width - 150, y: view.bounds.height - 100, width: 100, height: 40)
        rightButton.layer.cornerRadius = 10
        rightButton.backgroundColor = UIColor.systemBlue
        rightButton.setTitleColor(.white, for: .normal)
        rightButton.addTarget(self, action: #selector(moveRight), for: .touchUpInside)
        view.addSubview(rightButton)
    }
    
    @objc private func moveLeft() {
        let moveDistance: CGFloat = 30
        if playerCar.center.x - moveDistance >= playerCar.frame.width / 2 {
            playerCar.center.x -= moveDistance
        }
    }
    
    @objc private func moveRight() {
        let moveDistance: CGFloat = 30
        let screenWidth = view.bounds.width
        if playerCar.center.x + moveDistance <= screenWidth - playerCar.frame.width / 2 {
            playerCar.center.x += moveDistance
        }
    }
    
    private func updateGame() {
        guard !isGameOver && !isGamePaused else { return }
        gameTime += 1.0/60.0
        if gameTime - lastSpeedIncrease >= 5.0 {
            obstacleSpeed += 0.3
            lastSpeedIncrease = gameTime
        }
        
        for obstacle in obstacles {
            obstacle.center.y += obstacleSpeed
            if obstacle.center.y > view.bounds.height + obstacle.frame.height {
                score += 10
                updateScoreLabel()
                obstacle.removeFromSuperview()
                if let index = obstacles.firstIndex(of: obstacle) {
                    obstacles.remove(at: index)
                }
            }
        }
        
        if Int(gameTime * 60) % 3 == 0 {
            if checkCollision() {
                gameOver()
            }
        }
    }
    
    private func startGameTimer() {
        gameTimer = Timer.scheduledTimer(withTimeInterval: 1.0/60.0, repeats: true) { [weak self] _ in
            self?.updateGame()
        }
    }
    
    private func setupStartButton() {
        startButton = UIButton(type: .system)
        startButton.setTitle("Начать игру", for: .normal)
        startButton.titleLabel?.font = UIFont.systemFont(ofSize: 24, weight: .bold)
        startButton.frame = CGRect(x: 0, y: 0, width: 200, height: 60)
        startButton.center = CGPoint(x: view.bounds.width / 2, y: view.bounds.height / 2)
        startButton.layer.cornerRadius = 15
        startButton.backgroundColor = UIColor.systemGreen
        startButton.setTitleColor(.white, for: .normal)
        startButton.addTarget(self, action: #selector(startGame), for: .touchUpInside)
        view.addSubview(startButton)
    }
    
    @objc private func startGame() {
        isGamePaused = false
        startButton.isHidden = true
        score = 0
        updateScoreLabel()
        startObstacleTimer()
        startGameTimer()
    }
    
    private func setupScoreLabel() {
        scoreLabel = UILabel()
        scoreLabel.text = "Очки: 0"
        scoreLabel.font = UIFont.systemFont(ofSize: 24, weight: .bold)
        scoreLabel.textColor = .white
        scoreLabel.textAlignment = .center
        scoreLabel.backgroundColor = UIColor.black.withAlphaComponent(0.5)
        scoreLabel.layer.cornerRadius = 10
        scoreLabel.layer.masksToBounds = true
        
        let labelWidth: CGFloat = 150
        let labelHeight: CGFloat = 40
        scoreLabel.frame = CGRect(
            x: (view.bounds.width - labelWidth) / 2,
            y: 50,
            width: labelWidth,
            height: labelHeight
        )
        
        view.addSubview(scoreLabel)
    }
    
    private func updateScoreLabel() {
        scoreLabel.text = "Очки: \(score)"
    }
    
    private func checkCollision() -> Bool {
        let playerFrame = playerCar.frame
        
        for obstacle in obstacles {
            let obstacleFrame = obstacle.frame
            
            if playerFrame.intersects(obstacleFrame) {
                let playerInnerFrame = CGRect(
                    x: playerFrame.origin.x + playerFrame.width * 0.2,
                    y: playerFrame.origin.y + playerFrame.height * 0.2,
                    width: playerFrame.width * 0.6,
                    height: playerFrame.height * 0.6
                )
                
                let obstacleInnerFrame = CGRect(
                    x: obstacleFrame.origin.x + obstacleFrame.width * 0.2,
                    y: obstacleFrame.origin.y + obstacleFrame.height * 0.2,
                    width: obstacleFrame.width * 0.6,
                    height: obstacleFrame.height * 0.6
                )
                
                if playerInnerFrame.intersects(obstacleInnerFrame) {
                    return true
                }
            }
        }
        return false
    }
    
    private func gameOver() {
        
        guard !isGameOver else { return }
        isGameOver = true
        
        gameTimer?.invalidate()
        obstacleTimer?.invalidate()
        
        let alert = UIAlertController(
            title: "Игра окончена!",
            message: "Вы наехали на яму!\nВаш счет: \(score) очков",
            preferredStyle: .alert
        )
        
        let restartAction = UIAlertAction(title: "Начать заново", style: .default) { [weak self] _ in
            self?.restartGame()
        }
        
        alert.addAction(restartAction)
        present(alert, animated: true)
    }
    
    private func restartGame() {
        for obstacle in obstacles {
            obstacle.removeFromSuperview()
        }
        obstacles.removeAll()
        
        obstacleSpeed = 2
        gameTime = 0
        lastSpeedIncrease = 0
        score = 0
        isGameOver = false
        isGamePaused = true
        updateScoreLabel()
        
        playerCar.center.x = view.bounds.width / 2
        
        startButton.isHidden = false
        
        gameTimer?.invalidate()
        obstacleTimer?.invalidate()
    }
}
