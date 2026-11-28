package foxlite.extras;

import foxlite.math.FoxMathUtil;
import openfl.geom.Matrix3D;
import flixel.FlxSprite;
import openfl.display.DisplayObject;
import openfl.display.Shader;
import openfl.filters.ShaderFilter;
import flixel.FlxCamera;

/**
	This class copies its transform to **foxlite's flixel_sprite** shader

	Use it when you need openfl sprites rendered in flixel to have a 3D perspective

	__Note:__ The projection aspect ratio depends on the sprites's width and height, this can be
	adjusted using the camera's `aspect` property

	__Note 2:__ `FoxOfflineScene` will not work for this at the moment

	```haxe
	var sprite3D = new FlxFox3DSprite(yourSprite, new YourShader("foxlite/flixel_sprite"));
	
	// Once added, the sprite will be positioned and transformed at `sprite3D`
	scene.add(sprite3D);
	```
**/
class OpenFLFox3DSprite extends FoxObject {

	/**
		The Projection-View-Model matrix, this bakes all transforms to be used in a single uniform
	**/
	public var sprite:DisplayObject;

	/**
		The Projection-View-Model matrix, this bakes all transforms to be used in a single uniform
	**/
	public var MVP:Matrix3D = new Matrix3D();

	var shader:Shader;
	
	/**
		@param target the target sprite to be used
		@param shader the flixel shader to recieve the transformations
	**/
	public function new(target:Any, shader:Shader) {
		super();
		if (target is FlxCamera)
		{
			final camera = cast(target, FlxCamera);
			sprite = camera.flashSprite;
			camera.filters ??= [];
			camera.filters.push(new ShaderFilter(shader));
			shader.data.flixel_Screen.value = [camera.x, camera.y, 1 / camera.width, -1 / camera.height];
		}
		else if (target is DisplayObject)
		{
			sprite = cast target;
			sprite.filters ??= [];
			sprite.filters.push(new ShaderFilter(shader));
			//shader.data.flixel_Screen.value = [sprite.x, sprite.y, 1 / sprite.width, -1 / sprite.height];
		}
		this.shader = shader;
	}

	public override function draw(camera:FoxCamera) {
		super.draw(camera);
		if(shader == null) return;
		FoxMathUtil.bakeMVPToOutput(transform, camera.viewMatrix, camera.projectionMatrix, MVP);
		
		var data:openfl.display.ShaderData = shader.data;
		if(data.foxlite_MVP_row0 != null) {
			var a = MVP.rawData;
			data.foxlite_MVP_row0.value = [a[0],a[1],a[2],a[3]];
			data.foxlite_MVP_row1.value = [a[4],a[5],a[6],a[7]];
			data.foxlite_MVP_row2.value = [a[8],a[9],a[10],a[11]];
			data.foxlite_MVP_row3.value = [a[12],a[13],a[14],a[15]];
		}
	}

	public override function destroy() {
		MVP = null;
		sprite = null;
		super.destroy();
	}
}