## Creating a Level

Create a Scene with a Node2D as the root.

Instantiate a PlayerSpawn node and place it where you want the player to spawn. If there's no PlayerSpawn node, the player will spawn in at position 0,0.

The CameraBounds node can be used to define the camera limits for an area. After creating one, right click on it and enable Editable Children. Change the bounds of the child CollisionPolygon2D to define the camera limits.

The Goal node loads the targeted scene when touched. Just set the Next Level export var to the scene you want to load next. It doesn't necessarily have to be another level.
