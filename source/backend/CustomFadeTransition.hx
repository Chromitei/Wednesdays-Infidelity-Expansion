package backend;

class CustomFadeTransition extends MusicBeatSubstate
{
	public static var finishCallback:Void->Void;
	var isTransIn:Bool = false;
	var duration:Float;
	var sprA:FlxSprite;
	var sprB:FlxSprite;
	var framesList:Array<Int> = [for (i in 0...14) i];
	var progress:Float = 0;

	public function new(duration:Float, isTransIn:Bool)
	{
		this.duration = duration > 0 ? duration : 0.5;
		this.isTransIn = isTransIn;
		super();
	}

	override function create()
	{
		cameras = [FlxG.cameras.list[FlxG.cameras.list.length - 1]];
		sprA = makeSpr(); sprB = makeSpr();
		add(sprA); add(sprB);
		if (isTransIn) framesList.reverse();
		sprA.animation.frameIndex = framesList[0];
		sprB.animation.frameIndex = framesList[0];
		sprB.alpha = 0;
		super.create();
	}

	function makeSpr():FlxSprite
	{
		var spr = new FlxSprite();
		spr.frames = Paths.getSparrowAtlas('kevin_normal');
		spr.scrollFactor.set();
		spr.antialiasing = ClientPrefs.data.antialiasing;
		var s = Math.max(FlxG.width / 1280, FlxG.height / 720) * 1.1; // запас на тряску/зум
		spr.scale.set(s, s);
		spr.updateHitbox();
		spr.screenCenter();
		return spr;
	}

	override function update(elapsed:Float)
	{
		super.update(elapsed);
		progress = Math.min(1, progress + elapsed / duration);
		var seg = progress * (framesList.length - 1);
		var i:Int = Math.floor(seg);
		var t = seg - i;
		var next:Int = (i + 1 < framesList.length) ? (i + 1) : (framesList.length - 1);
		sprA.animation.frameIndex = framesList[i];
		sprB.animation.frameIndex = framesList[next];
		sprB.alpha = t;
		if (progress >= 1) close();
	}

	// Don't delete this
	override function close():Void
	{
		super.close();
		if (finishCallback != null) { finishCallback(); finishCallback = null; }
	}
}