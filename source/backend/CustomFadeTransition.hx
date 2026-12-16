package backend;

class CustomFadeTransition extends MusicBeatSubstate
{
	public static var finishCallback:Void->Void;

	var isTransIn:Bool = false;
	var duration:Float;

	var blackBack:FlxSprite; // чёрная подложка на весь экран (страховка от просветов)
	var sprA:FlxSprite;      // текущий кадр
	var sprB:FlxSprite;      // следующий кадр (для кроссфейда)

	// только уникальные кадры: без дублей 0001/0002/0010 и чёрного хвоста 0017+
	var framesList:Array<Int> = [0, 3, 4, 5, 6, 7, 8, 9, 11, 12, 13, 14, 15, 16];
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

		blackBack = new FlxSprite().makeGraphic(1, 1, FlxColor.BLACK);
		blackBack.scale.set(FlxG.width, FlxG.height);
		blackBack.updateHitbox();
		blackBack.scrollFactor.set();
		blackBack.alpha = isTransIn ? 1 : 0;
		add(blackBack);

		sprA = makeSpr();
		sprB = makeSpr();
		add(sprA);
		add(sprB);

		if (isTransIn) framesList.reverse();

		// стартовое состояние, чтобы первый кадр уже был правильным
		sprA.animation.frameIndex = framesList[0];
		sprB.animation.frameIndex = framesList[0];
		centerSpr(sprA, framesList[0]);
		centerSpr(sprB, framesList[0]);
		sprB.alpha = 0;

		super.create();
	}

	function makeSpr():FlxSprite
	{
		var spr:FlxSprite = new FlxSprite();
		spr.frames = Paths.getSparrowAtlas('kevin_normal');
		spr.scrollFactor.set();
		spr.antialiasing = ClientPrefs.data.antialiasing;

		// масштаб с запасом: прозрачные вырезы по краям кадров уходят за экран
		spr.scale.set(1.5, 1.5);
		spr.updateHitbox();
		return spr;
	}

	// центрируем нарисованную часть текущего кадра, чтобы кружок был по центру экрана
	function centerSpr(spr:FlxSprite, frameIndex:Int):Void
	{
		var fr = spr.frames.frames[frameIndex];
		var s:Float = spr.scale.x;
		var cx:Float = fr.offset.x + fr.frame.width / 2;
		var cy:Float = fr.offset.y + fr.frame.height / 2;
		spr.x = FlxG.width / 2 - cx * s;
		spr.y = FlxG.height / 2 - cy * s;
	}

	override function update(elapsed:Float)
	{
		super.update(elapsed);
		progress = Math.min(1, progress + elapsed / duration);

		// кроссфейд между соседними кадрами вместо резких скачков
		var seg:Float = progress * (framesList.length - 1);
		var i:Int = Math.floor(seg);
		var t:Float = seg - i;
		var next:Int = (i + 1 < framesList.length) ? (i + 1) : (framesList.length - 1);

		sprA.animation.frameIndex = framesList[i];
		sprB.animation.frameIndex = framesList[next];
		centerSpr(sprA, framesList[i]);
		centerSpr(sprB, framesList[next]);
		sprB.alpha = t;

		// подложка: при закрытии проявляется к середине, при открытии уходит в начале
		var p:Float = isTransIn ? 1 - progress : progress;
		blackBack.alpha = FlxEase.quadIn(FlxMath.bound((p - 0.35) / 0.4, 0, 1));

		if (progress >= 1)
			close();
	}

	// Don't delete this
	override function close():Void
	{
		super.close();
		if (finishCallback != null)
		{
			finishCallback();
			finishCallback = null;
		}
	}
}