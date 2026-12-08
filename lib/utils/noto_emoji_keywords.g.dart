// 由 tool/generate_noto_emoji.py 生成，请勿手改。
// 格式：name|zhCore|zhExtra(逗号分隔)|enExtra(空格分隔)
const notoEmojiKeywordRows = r'''
grinning_face|嘿嘿|笑脸,高兴|cheerful cheery grin happy laugh nice smile smiling teeth
smiley|哈哈|太棒了,开口笑,开口笑脸,笑脸,高兴|awesome grin happy mouth open smile smiling teeth yay
grinning_face_with_smiling_eyes|大笑|哈哈,开口而笑的脸,开心,露齿而笑,高兴|eye grin happy laugh lol mouth open
grin|嘻嘻|笑脸,笑颜,露齿而笑|eye grinning happy nice smile teeth
laughing|斜眼笑|lol,咧嘴笑,哈哈,开心,眯眼,眯眼大笑,高兴|closed eyes haha hahaha happy laugh lol mouth open rofl smile smiling
sweat_smile|苦笑|冷汗,出汗,开口冒冷汗的脸,汗,泄气,紧张|cold dejected excited mouth nervous open smiling stress stressed
rofl|笑得满地打滚|lolol,乐翻了,哈哈,地板,太扯了,满地打滚的笑,笑得流泪,超扯|crying funny haha happy hehe hilarious joy laugh lmao lol roflmao tear
joy|笑哭了|lol,喜极而泣,大笑,眼泪|crying feels funny haha happy hehe hilarious laugh lmao lol rofl roflmao tear
slightly_smiling_face|呵呵|开心,浅笑的脸,笑|happy
upside_down_face|倒脸|好玩,好笑,颠倒,颠倒的脸|hehe smile
melting_face|融化|冷笑,哈哈,尴尬,微笑,消失,液体,溶解,热|disappear dissolve embarrassed haha heat hot liquid lol melt sarcasm sarcastic
wink|眨眼|媚眼,撩拨,眨眼的脸,笑|flirt heartbreaker sexy slide tease winks
blush|羞涩微笑|害羞,满意,笑脸相迎,脸红|eye glad satisfied smile
innocent|微笑天使|光环,天真,幻想,顶罩光环的笑脸|angel angelic angels blessed fairy fairytale fantasy happy peaceful smile spirit tale
smiling_face_with_three_hearts|喜笑颜开|三颗爱心的笑脸,心,我爱你,爱慕,相爱,笑脸,迷恋,陷入爱河|adore crush heart ily love romance smile you
heart_eyes|花痴|我爱你,爱,红心|143 bae eye feels hearts ily kisses love romance romantic smile xoxo
star_struck|好崇拜哦|兴奋,咧嘴笑,满天星,满眼星,追星族,露齿笑|excited eyes grinning smile starry eyed wow
face_blowing_a_kiss|飞吻|亲亲,想你,我爱你,眨眼|adorbs bae flirt ily love lover miss muah romantic smooch xoxo you
kissing_face|亲亲|亲吻,吻|143 date dating flirt ily kiss love smooch smooches xoxo you
smiling_face|微笑|呵呵,开心,放松|happy outlined relaxed smile
kissing_face_with_closed_eyes|羞涩亲亲|吻,我爱你,闭眼,闭眼亲吻|143 bae blush date dating eye flirt ily kisses smooches xoxo
kissing_face_with_smiling_eyes|微笑亲亲|吻,笑颜亲吻|143 closed date dating eye flirt ily kiss kisses love night smile
smiling_face_with_tear|含泪的笑脸|喜悦,喜极而泣,幸福,微笑,微笑的,感动,感动的,感恩的,感激,眼泪,笑中带泪,自豪,苦中作乐,释怀的,骄傲的|glad grateful happy joy pain proud relieved smile smiley touched
face_savoring_food|好吃|口水,哈喇子,津津有味,流口水,美味|delicious eat full hungry savor smile smiling tasty um yummy
face_with_tongue|吐舌|吐舌头的脸,太好了,舌头,调皮|awesome cool nice party sweet
winking_face_with_tongue|单眼吐舌|古怪,开玩笑,怪人,挤眉弄眼|crazy epic funny joke loopy nutty party wacky weirdo wink yolo
zany_face|滑稽|大小眼,大眼,小眼,滑稽的脸,疯狂的脸,疯眼,疯脸|eye eyes goofy large small
squinting_face_with_tongue|眯眼吐舌|可怕,尝,眼睛,都好,随便|eye gross horrible omg taste whatever yolo
money_mouth_face|发财|拜金,见钱眼开,金钱至上,钱|paid
hugs|抱抱|拥抱,笑|hug
face_with_hand_over_mouth|不说|不可说,傻笑,吃吃傻笑,哎呀,意外,捂嘴而笑,猛然发现,秘密|giggle giggling oops realization secret shock sudden surprise whoops
face_with_open_eyes_and_hand_over_mouth|睁眼捂嘴|哇塞,哑口无言,害怕,尴尬,怀疑,惊奇,惊愕,惊讶,敬畏,震惊|amazement awe disbelief embarrass gasp omg quiet scared shock surprise
face_with_peeking_eye|偷看|偷窥,凝视,害怕,害羞,尴尬,迷住|captivated embarrass hide hiding peek peep scared shy stare
shushing_face|安静的脸|嘘,嘘声手势的脸|quiet shh shush
thinking|想一想|思考,想事情|chin consider hmm ponder pondering wondering
saluting_face|致敬|军队,好,好的,收到,敬礼,是,阳光|good luck ma am ok respect salute sir troops yes
zipper_mouth_face|闭嘴|住嘴,封口,秘密|keep quiet secret shut zip
face_with_raised_eyebrow|挑眉|不信任,不敢置信,不赞同,怀疑,氧起眉毛的脸,眉毛上挑的脸|disapproval disbelief distrust emoji hmm mild skeptic skeptical skepticism surprise what
neutral_face|冷漠|无感,表情空洞,面无表情|awkward blank deadpan expressionless fine jealous meh oh shade straight unamused unhappy unimpressed whatever
expressionless_face|无语|没有反应,绷着脸,茫然,面无表情|awkward dead fine inexpressive jealous meh not oh omg straight uh unhappy unimpressed whatever
face_without_mouth|沉默|嘴,安静,没嘴,秘密|awkward blank expressionless mouthless mute quiet secret silence silent speechless
dotted_line_face|虚线脸|内向,无所谓,沮丧,消失,隐形,隐藏|depressed disappear hidden hide introvert invisible meh whatever wtv
face_in_clouds|迷茫||absentminded fog head
smirking_face|得意|假笑,冷笑,得意的笑,诡异地笑|boss dapper flirt homie kidding leer shade slick sly smug snicker suave suspicious swag
unamused_face|不高兴|不屑,不服,不爽的脸,郁闷,鄙视,随便啦|bored fine jealous jel jelly pissed smh ugh uhh unhappy weird whatever
roll_eyes|翻白眼|不敢苟同,无语,随便啦|eyeroll shade ugh whatever
grimacing|龇牙咧嘴|咬牙切齿,尴尬,牙医,露齿,露齿而笑,鬼脸|awk awkward dentist grimace grinning smile smiling
face_exhaling|呼气|叹息,叹气,吹气,呼气的脸,唉,无奈,松一口气,疲惫,笑脸,释然|blow blowing exhale exhausted gasp groan relief sigh smiley smoke whisper whistle
lying_face|说谎|匹诺曹,长鼻子,长鼻子脸|liar lie pinocchio
shaking_face|颤抖|哇,地震,天啊,惊喜,惊慌,晕头转向,疯狂,震动,震惊|crazy daze earthquake omg panic shock surprise vibrate whoa wow
head_shaking_horizontally|左右摇头|否定|no shake
head_shaking_vertically|上下点头|点头，肯定|nod yes
relieved_face|松了口气|如释重负,松口气,蝉|calm peace relief zen
pensive_face|沉思|失落,心事重重,忧虑|awful bored dejected died disappointed losing lost sad sucks
sleepy_face|困|哭,想睡,满脸睡容,疲惫,睡觉,瞌睡|crying good night sad sleep sleeping tired
drooling_face|流口水|垂涎,垂涎三尺,流口水的脸|
sleeping_face|睡着了|呼噜,小睡,想睡,打呼,晚安,睡容,睡觉,累,累了|bed bedtime good goodnight nap night sleep tired whatever yawn zzz
face_with_bags_under_eyes|有眼袋|厌倦,困倦,晚睡,熬夜,疲倦,疲劳,疲惫|bored exhausted fatigued late sleepy tired weary
face_with_medical_mask|感冒|医生,口罩,戴口罩,戴口罩的脸,生病,病菌|cold dentist dermatologist doctor dr germs medicine sick
face_with_thermometer|发烧|体温计,咬着体温计的脸,温度计,生病,量体温|ill sick
face_with_head_bandage|受伤|头绑绷带,打绷带|hurt injury ouch
nauseated_face|恶心|吐,呕,恶心作呕的脸,脸绿了|gross nasty sick vomit
face_vomiting|呕吐|不舒服,呕吐的脸,生病,病容,病恹恹|barf ew gross sick spew throw up vomit
sneezing_face|打喷嚏|打喷嚏的脸,生病,鼻涕|fever flu gesundheit sick sneeze
hot_face|脸发烧|中暑,冒汗,出汗,发热,吐舌,心狂跳,热,脸红|dying feverish heat panting red faced stroke sweating tongue
cold_face|冷脸|冰柱,冷冰冰,冻,冻僵,满面寒霜,脸色发青,蓝色,零下|blue faced freezing frostbite icicles subzero teeth
woozy_face|头昏眼花|两眼不平,喝醉,嘴唇颤抖,头晕目眩,头晕眼花,微醉,微醺,波浪嘴形,眩晕的脸,醉醺醺|dizzy drunk eyes intoxicated mouth tipsy uneven wavy
face_with_crossed_out_eyes|晕头转向|头晕,头晕眼花,晕头的脸|dead feels knocked sick tired
face_with_spiral_eyes|晕|哇,哎呀,笑脸,迷糊|confused dizzy hypnotized omg smiley trouble whoa woah woozy
exploding_head|爆炸头|不可能,印象深刻,吓到了,惊吓,震惊|blown explode mind mindblown no shocked way
cowboy_hat_face|牛仔帽脸||cowgirl
partying_face|聚会笑脸|号角,喝彩,帽子,庆祝,派对,狂欢的脸,生日,节日快乐|bday birthday celebrate celebration excited happy hat hooray horn party
disguised_face|伪装的脸|人物,眉毛,眼镜,胡子,间谍,隐瞒身份,鼻子|disguise eyebrow glasses incognito moustache mustache nose person spy tache tash
smiling_face_with_sunglasses|墨镜笑脸|太阳镜,眼镜,耶,酷|awesome beach bright bro chilling cool rad relaxed shades slay smile style swag win
nerd_face|书呆子脸|专家,天才,奇葩,宅男,极客,眼镜,眼镜笑脸,聪明|brainy clever expert geek gifted glasses intelligent smart
face_with_monocle|带单片眼镜的脸|单眼镜,古板,奢华,富有,戴单眼镜的脸|classy fancy rich stuffy wealthy
confused|困扰|不懂,不确定,困惑,疑惑|befuddled confusing dunno frown hm meh not sad sorry sure
face_with_diagonal_mouth|郁闷|不相信,不确定,困惑,失望,怀疑,无所谓,无聊,沮丧,疑惑,迷惘|confused confusion disappointed doubt doubtful frustrated frustration meh skeptical unsure whatever wtv
worried|担心|不高兴,伤心,忧心的脸,意外,担忧,焦虑,紧张|anxious butterflies nerves nervous sad stress stressed surprised worry
slightly_frowning_face|微微不满|不开心,不高兴,不高兴的脸,委屈,小委屈,心情不好|sad
frowning|不满|不爽,不高兴,委屈,皱眉,皱眉的脸|frown sad
open_mouth|吃惊|同情,啊,忘记,我不信,我的天|believe forgot omg shocked surprised sympathy unbelievable unreal whoa wow you
hushed_face|缄默|吃惊,哦,我的天,静而无语|epic omg stunned surprised whoa woah
astonished_face|震惊|不可以,惊讶,惊讶的脸,没可能,绝不|cost no omg shocked totally way
flushed_face|脸红|困惑,天呀,害羞,羞涩,茫然,迷茫,难以置信|amazed awkward crazy dazed dead disbelief embarrassed geez heat hot impressed jeez what wow
pleading_face|恳求的脸|可怜兮兮的眼神,大眼睛,小狗的脸,怜悯,祈求,祈求的脸,请求|begging big eyes mercy not please pretty puppy sad why
face_holding_back_tears|忍住泪水|哭泣,喜极而泣,尴尬,悲伤,情绪,感激,感谢,抗拒,拜托,生气,自豪|admiration aww cry embarrassed feelings grateful gratitude joy please proud resist sad
frowning_face_with_open_mouth|啊|惊讶,意外,目瞪口呆|caught frown guard scared scary surprise what wow
anguished_face|极度痛苦|痛啊,难受|forgot scared scary stressed surprise unhappy what wow
fearful|害怕|不安,恐怖,恐惧|afraid anxious blame fear scared worried
anxious_face_with_sweat|冷汗|张嘴冒冷汗的脸,惊讶,无语,焦虑,紧张|blue eek mouth nervous open rushed scared yikes
sad_but_relieved_face|失望但如释重负|下次吧,出冷汗,失望但解脱|anxious call close complicated not sweat time whew
cry|哭|伤心,哀伤,泪|awful feels miss sad tear triste unhappy
sob|放声大哭|放声大哭的脸,泪,痛哭|bawling cry sad tear tears unhappy
scream|吓死了|害怕,尖叫,恐怖,惊吓大叫的脸|epic fearful munch scared screamer shocked surprised woah
confounded_face|困惑|困惑的脸,焦头烂额,纠结|annoyed confused cringe distraught feels frustrated mad sad
persevering_face|痛苦|专注,入定,头痛,忍耐,难受|concentrate concentration focus headache
disappointed_face|失望|不高兴,失望的脸,难过|awful blame dejected fail losing sad unhappy
downcast_face_with_sweat|汗|冒冷汗,冷,尴尬,担心|close cold feels headache nervous sad scared yikes
weary_face|累死了|疲倦,疲劳,疲惫|crying fail feels hungry mad nooo sad sleepy tired unhappy
tired_face|累|倦容,疲倦,疲劳,疲惫|cost feels nap sad sneeze
yawning_face|打呵欠|哈欠,困,困倦,夜里,打哈欠,打哈欠的脸,无聊,昏昏欲睡,晚安,疲倦,累|bedtime bored goodnight nap night sleep sleepy tired whatever yawn zzz
face_with_steam_from_nose|傲慢|不爽,愤怒,气炸了,胜利,自负,赢,趾高气昂|anger angry feels fume fuming furious fury mad unhappy won
enraged_face|怒火中烧|发火,发飙,生气|anger angry feels mad maddening pouting red shade unhappy upset
angry|生气|不爽,不高兴,怒,愤怒|anger blame feels frustrated mad maddening rage shade unhappy upset
face_with_symbols_on_mouth|嘴上有符号的脸|不爽,发誓,咒骂,生气,碎碎唸的脸,诅咒|censor cursing cussing mad pissed swearing
smiling_face_with_horns|恶魔微笑|幻想,犄角,神话故事,邪魔|demon devil evil fairy fairytale fantasy purple shade smile tale
angry_face_with_horns|生气的恶魔|带角的怒容,幻想,犄角,顽童|demon devil evil fairy fairytale fantasy mischievous purple shade tale
skull|头骨|妖怪,怪兽,死亡,神话故事,身体,骷髅|body dead death fairy fairytale lmao monster tale yolo
skull_and_crossbones|骷髅|交叉股骨,头骨,妖怪,怪物,死亡,海盗,骨头|bone dead death monster
poop|大便|好臭,屎,怪物,粑粑,臭|bs comic doo dung fml monster smelly smh stink stinks stinky turd
clown_face|小丑脸||
ogre|食人魔|吓人,妖怪,幻想,日本,神话故事,面具,鬼,魔鬼|creature devil fairy fairytale fantasy mask monster scary tale
goblin|小妖精|妖怪,幻想,怪物,日本,神话故事,鬼|angry creature fairy fairytale fantasy mask mean monster tale
ghost|鬼|万圣节,妖怪,幻想,幽灵,怪物,神话故事|boo creature excited fairy fairytale fantasy halloween haunting monster scary silly tale
alien|外星人|ufo,外太空,太空,幻想,星际,飞碟|creature extraterrestrial fairy fairytale fantasy monster space tale ufo
alien_monster|外星怪物|ufo,外星人,太空,星际,飞碟|creature extraterrestrial fairy fairytale fantasy game gamer games pixelated tale ufo
robot|机器人|怪物|monster
grinning_cat|大笑的猫|哈哈,猫脸|animal mouth open smile smiling
grinning_cat_with_smiling_eyes|微笑的猫|呵呵,猫脸,笑颜逐开|animal eye grin
joy_cat|笑出眼泪的猫|喜极而泣,快乐,猫脸|animal laugh laughing lol tear
smiling_cat_with_heart_eyes|花痴的猫|WC,喜欢,心,猫脸|animal eye love smile
cat_with_wry_smile|奸笑的猫|嘲讽笑容,猫脸,讽刺|animal ironic
kissing_cat|亲亲猫|吻,猫脸,猫脸亲亲,闭眼亲亲的猫脸|animal closed eye eyes kiss
weary_cat|疲倦的猫|惊讶,猫脸,疲劳,疲惫,累|animal oh surprised
crying_cat|哭泣的猫|泪,猫脸,眼泪,难过|animal cry sad tear
pouting_cat|生气的猫|猫脸|animal
see_no_evil_monkey|非礼勿视|不许看,别看,尴尬,糗,蒙住眼睛,蒙眼|embarrassed forbidden forgot gesture hide omg prohibited scared secret smh watch
hear_no_evil_monkey|非礼勿听|嘘,堵上耳朵,堵耳,猴子|animal ears forbidden gesture listen not prohibited secret shh tmi
speak_no_evil_monkey|非礼勿言|不许说,捂上嘴巴,捂嘴,秘密|animal forbidden gesture not oops prohibited quiet secret stealth
love_letter|情书|信,心,邮件|heart mail romance valentine
heart_with_arrow|心中箭了|一箭穿心,丘比特,我爱你,浪漫,爱情,红心|143 adorbs date emotion ily love romance valentine
heart_with_ribbon|系有缎带的心|我爱你,爱的礼物,绑丝带的心,送你一颗心|143 anniversary emotion ily kisses valentine xoxo
sparkling_heart|闪亮的心|我爱你,激动,红心|143 emotion excited good ily kisses morning night sparkle xoxo
growing_heart|搏动的心|亲亲,吻,我爱你,激动,红心,紧张|143 emotion excited ily kisses muah nervous pulse xoxo
beating_heart|心跳|心动,我爱你,爱|143 cardio emotion ily love pulsating pulse
revolving_hearts|舞动的心|我爱你,旋转,涌动,跃动|143 adorbs anniversary emotion heart
two_hearts|两颗心|我爱你,爱情|143 anniversary date dating emotion heart ily kisses love loving xoxo
heart_decoration|心型装饰|我爱你|143 emotion hearth purple white
heart_exclamation|心叹号|心动,标点符号|punctuation
broken_heart|心碎|伤心|break crushed emotion heartbroken lonely sad
heart_on_fire|火上之心|渴望,燃烧,爱|burn love lust sacred
mending_heart|修复受伤的心灵|修补,恢复,痊愈|healthier improving recovering recuperating well
heart|红心|爱|emotion love
pink_heart|粉红色的心|可爱,喜欢,感情,我爱你,爱,特殊,甜蜜,讨人喜欢|143 adorable cute emotion ily like love special sweet
orange_heart|橙心|橘心,橘色,橘色的心|143
yellow_heart|黄心|我爱你|143 cardiac emotion ily love
green_heart|绿心|我爱你|143 emotion ily love romantic
blue_heart|蓝心|我爱你|143 emotion ily love romance
light_blue_heart|浅蓝色的心|可爱,喜欢,天蓝,感情,我爱你,爱,特殊,蓝绿,蓝绿色,青色|143 cute cyan emotion ily like love sky special teal
purple_heart|紫心|我爱你|143 bestest emotion ily love
brown_heart|棕心|心形,棕色,棕色爱心,爱心|143
black_heart|黑心|邪恶,黑色,黑色的心|evil wicked
grey_heart|灰心|感情,我爱你,暗灰,灰色,爱,特殊,银,银色|143 emotion gray ily love silver slate special
white_heart|白心|心形,爱心,白色,白色爱心|143
kiss_mark|唇印|亲吻,吻,性感,接吻,浪漫|dating emotion heart kissing lips romance sexy
100|一百分|100,满分,百分百,绝对,考试|agree clearly definitely faithful fleek full keep perfect point score true truth yup
anger_symbol|怒|火大,生气,青筋|angry comic mad upset
collision|爆炸|撞,旺|bomb collide comic explode
dizzy|头晕|头晕目眩,星星,流星|comic shining shooting star stars
sweat_droplets|汗滴|喷溅,小水滴,小水珠,泼贱,溅|comic drip droplet splashing squirt water wet work workout
dashing_away|尾气|扬尘而去,放屁,烟,疾驰而去,飞奔而去|cloud comic fart fast go gone gotta running smoke
hole|洞|井盖,坑,陷阱|
speech_balloon|话语气泡|发言,对话框,气泡对话框,气球,漫画|bubble comic dialog message sms talk text typing
eye_in_speech_bubble|眼睛对话框|目擊|balloon witness
left_speech_bubble|朝左的话语气泡|对话框|balloon dialog
right_anger_bubble|愤怒话语气泡|右倾愤怒对话框,对话框|angry balloon mad
thought_balloon|内心活动气泡|对话框,思想,思想活动,想法,梦,泡泡对话框,白日梦|bubble cartoon cloud comic daydream decisions dream idea invent invention realize think thoughts wonder
zzz|睡着|呼噜,困了,想睡,打呼,晚安,疲倦|comic good goodnight night sleep sleeping sleepy tired
waving_hand|挥手|你好,再见,嗨,在吗,等一下,等等,该走了|bye cya g2g greetings gtg hello hey hi later outtie ttfn ttyl yo you
raised_back_of_hand|立起的手背|举起,举起手背|backhand
hand_with_fingers_splayed|手掌|举起张开的手掌,击掌,布,禁止|finger stop
raised_hand|举起手|举手,举起的手,五指,停,击掌|five high stop
vulcan_salute|瓦肯举手礼|敬礼,斯波克,星际迷航|finger hands
rightwards_hand|向右的手|伸手,右手,握手|handshake hold reach right rightward shake
leftwards_hand|向左的手|伸手,左手,握手|handshake hold left leftward reach shake
palm_down_hand|掌心向下的手|下投,扔掉,拿起,捡起,解散,驱赶|dismiss drop dropped pick shoo up
palm_up_hand|掌心向上的手|不知道,召唤,告诉我,拿着,接住,提供,过来,送出|beckon catch come hold know lift me offer tell
leftwards_pushing_hand|向左推|中止,停止,击掌,往左,手,拒绝,暂停,等等,阻挡|block five halt high hold leftward pause push refuse slap stop wait
rightwards_pushing_hand|向右推|中止,停止,击掌,往右,手,拒绝,暂停,等等,阻挡|block five halt high hold pause push refuse rightward slap stop wait
ok_hand|OK|OK 手势,可以,同意,好的,当然,手,没问题,确定|awesome bet dope fleek fosho got gotcha legit okay pinch rad sure sweet three
pinched_fingers|捏手指|为什么,你到底在说什么,匮乏,审讯,强调,您要什么,手势,挖苦,放松点|gesture hand hold huh interrogation patience relax sarcastic ugh what zip
pinching_hand|捏合的手势|一点,一点点,小,少,少量,手指,捏着,某种程度上|amount bit fingers little small sort
victory_hand|胜利手势|V,和平,成功|peace
crossed_fingers|交叉的手指|幸运,祝好运|cross finger hand luck
hand_with_index_finger_and_thumb_crossed|食指与拇指交叉的手|响指,心,昂贵,比心,爱,爱心,金钱,钞票|expensive heart love money snap
love_you_gesture|爱你的手势|三种,我爱你|fingers hand ily three
sign_of_the_horns|摇滚|手,摇滚精神,燥起来,角,金属礼|finger hand rock
call_me_hand|给我打电话|手,打电话给我,给我打电话的手势|hang loose shaka
backhand_index_pointing_left|反手食指向左指|指左|finger hand
backhand_index_pointing_right|反手食指向右指|指右|finger hand
backhand_index_pointing_up|反手食指向上指|指上|finger hand
fu|竖中指|反手,手|
backhand_index_pointing_down|反手食指向下指|指下|finger hand
index_pointing_up|食指向上指|手,指上|finger hand this
index_pointing_at_the_viewer|指向观察者的食指|伸出手指,你,戳,手指|finger hand poke you
+1|拇指向上|同意,好,手,真棒,赞,赞成,顶一下|good hand like thumb yes
-1|拇指向下|不赞成,反对,否决,手,责备|bad dislike good hand no nope thumb
raised_fist|举起拳头|举拳,团结,手,握拳|clenched hand punch solidarity
oncoming_fist|出拳|完全同意,手,打,挥拳过来,绝对正确|absolutely agree boom bro bruh bump clenched correct hand knuckle pound rock ttyl
left_facing_fist|朝左的拳头||leftwards
right_facing_fist|朝右的拳头|手|rightwards
clap|鼓掌|干得好,恭喜,拍手,赞成|applause approval awesome congrats congratulations excited good great hand homie job nice prayed well yay
raising_hands|举双手|举手,击掌,庆祝|celebration gesture hand hooray praise
heart_hands|做成心形的双手|比心,爱,爱你,爱心|love you
open_hands|张开双手|十,摊手|hand hug jazz swerve
palms_up_together|掌心向上托起|双掌,双掌向上,希望,祈祷,祷告|cupped dua hands pray prayer wish
handshake|握手|一言为定,会面,协议,君子协定|agreement deal hand meeting shake
folded_hands|双手合十|合掌,感恩,拜托,祈求,祈祷,祈福,祝福,谢谢|appreciate ask beg blessed bow cmon gesture hand please thanks thx
writing_hand|写字|手,笔|write
nail_polish|涂指甲油|修指甲,忙完了,护手,美甲,闷,随便啦|bored cosmetics done makeup manicure whatever
selfie|自拍|手机,相机|camera phone
flexed_biceps|肌肉|二头肌,健身房,强壮|arm beast bench bodybuilder bro curls flex gains gym jacked press ripped strong weightlift
mechanical_arm|机械手臂|义肢,无障碍|accessibility prosthetic
mechanical_leg|机械腿|义肢,无障碍|accessibility prosthetic
leg|腿|肢体,脚,跛行,踢|bent foot kick knee limb
foot|脚|足踝,踏,踝,踢,踩,踱|ankle feet kick stomp
ear|耳朵|仔细听,听|body ears hear hearing listen listening sound
ear_with_hearing_aid|戴助听器的耳朵|听力障碍,听障,失聪,无障碍,耳聋,聋|accessibility hard
nose|鼻子|嗅,气味,闻|body noses nosey odor smell smells
brain|脑|智慧,智能,聪明|intelligent smart
anatomical_heart|心脏器官|中心,心率,心脏病学,心跳,真心,红心,解剖,身体|beat cardiology heartbeat organ pulse real red
lungs|肺|吸气,呼吸,呼吸作用,呼气,器官,身体|breath breathe exhalation inhalation lung organ respiration
tooth|牙齿|牙医,牙科医生,珍珠色,白色|dentist pearly teeth white
bone|骨头|叉骨,狗,骨骼|bones dog skeleton wishbone
eyes|双眼|看,眼睛,窥视,身体|body eye googly look looking omg peep see seeing
eye|眼睛|单眼,看,身体|body one
tongue|舌头|啧啧地喝,舔,身体|body lick slurp
mouth|嘴|口,口红,吻,唇,唇膏|beauty body kiss kissing lipstick
biting_lip|咬住嘴唇|不舒服,口红,咬嘴唇,害怕,性感,担心,接吻,焦虑,紧张,调情|anxious bite fear flirt flirting kiss lipstick nervous sexy uncomfortable worried worry
baby|小宝贝|孩子,宝宝,小毛头|babies children goo infant newborn pregnant young
child|儿童|中性,小孩,年轻人,性别不明,性别中立|bright eyed grandchild kid young younger
boy|男孩|儿童,孩子,小孩|bright eyed child grandson kid son young younger
girl|女孩|儿童,大眼女孩,女儿,孩子,小孩|bright eyed child daughter granddaughter kid virgo young younger zodiac
person|成人|中性,性别中立,性格不明|
person_blond_hair|金色头发的人|金发|haired human
man|男人|兄弟,成人|adult bro
person_beard|有胡子的人|大胡子,男,络腮胡,胡须,腮帮子,连鬓胡子|whiskers
man_beard|有络腮胡子的男人||bearded whiskers
woman_beard|有络腮胡子的女人||bearded whiskers
man_red_hair|男人: 红发|兄弟,成人|adult bro
man_curly_hair|男人: 卷发|兄弟,成人|adult bro
man_white_hair|男人: 白发|兄弟,成人|adult bro
man_bald|男人: 秃顶|兄弟,成人|adult bro
woman|女人|淑女,金发|adult lady
woman_red_hair|女人: 红发|淑女,金发|adult lady
person_red_hair|成人: 红发|中性,性别中立,性格不明|adult
woman_curly_hair|女人: 卷发|淑女,金发|adult lady
person_curly_hair|成人: 卷发|中性,性别中立,性格不明|adult
woman_white_hair|女人: 白发|淑女,金发|adult lady
person_white_hair|成人: 白发|中性,性别中立,性格不明|adult
woman_bald|女人: 秃顶|淑女,金发|adult lady
person_bald|成人: 秃顶|中性,性别中立,性格不明|adult
blonde_woman|金发女||haired
blonde_man|金发男||haired
older_person|老年人|中性,性别不明,性别中性,成人,熟龄,老人,老男人,老龄|elderly grandparent wise
old_man|老爷爷|祖父,秃头,老人,老头|adult bald elderly gramps grandfather wise
old_woman|老奶奶|祖母,老人,老太|adult elderly grandmother granny lady wise
person_frowning|皱眉|不开心,不满,不爽,失望,心烦意乱,恼火,沮丧,皱眉的人|annoyed disappointed disgruntled disturbed frown frustrated gesture irritated upset
man_frowning|皱眉男|不开心,表情|annoyed disappointed disgruntled disturbed frown frustrated gesture irritated upset
woman_frowning|皱眉女|不开心|annoyed disappointed disgruntled disturbed frown frustrated gesture irritated upset
person_pouting|撅嘴|不开心,不高兴,低落,噘嘴,失望,怒视,撅嘴的人,生闷气,皱眉,苦相,表情|disappointed downtrodden frown grimace scowl sulk upset whine
man_pouting|撅嘴男|不开心,噘嘴,表情|disappointed downtrodden frown grimace scowl sulk upset whine
woman_pouting|撅嘴女|不开心,噘嘴|disappointed downtrodden frown grimace scowl sulk upset whine
person_gesturing_no|禁止手势|不允许,不可能,不行,不通过,反对,用手势表示不的人|forbidden gesture hand not prohibit
man_gesturing_no|禁止手势男|不行,反对|forbidden gesture hand not prohibit
woman_gesturing_no|禁止手势女|不行,反对|forbidden gesture hand not prohibit
person_gesturing_ok|OK手势|ok,同意,女子用手势表示好,好的,摆姿势,锻炼|exercise gesture hand omg
man_gesturing_ok|OK手势男|ok,ok手势男,可以,同意,好的,运动|exercise gesture hand omg
woman_gesturing_ok|OK手势女|可以,同意,好的|exercise gesture hand omg
person_tipping_hand|前台|介绍,伸手给小费,信息,八卦,帮助,手,拨弄头发,自信时髦,请您离开,随便啦|fetch flick flip gossip sarcasm sarcastic sassy seriously whatever
man_tipping_hand|前台男|嘲讽,小费|fetch flick flip gossip sarcasm sarcastic sassy seriously whatever
woman_tipping_hand|前台女||fetch flick flip gossip sarcasm sarcastic sassy seriously whatever
person_raising_hand|举手|举手的人,嗨,开心,我参加,我可以帮忙,我知道,看这里,选我|gesture here know me pick question raise
man_raising_hand|男生举手|发问,手势|gesture here know me pick question raise
woman_raising_hand|女生举手||gesture here know me pick question raise
deaf_person|失聪者|听力,听力障碍,听障,无障碍,耳朵,耳聋,聋|accessibility ear gesture hear
deaf_man|失聪的男人|听力障碍,耳朵,聋|accessibility ear gesture hear
deaf_woman|失聪的女人|听力障碍,耳朵,聋|accessibility ear gesture hear
person_bowing|鞠躬|不好意思,冥想,姿势,对不起,惭愧,感谢,懊悔,祈求宽恕,道歉,鞠躬的人|apology ask beg bow favor forgive gesture meditate meditation pity regret sorry
man_bowing|男生鞠躬|不好意思,对不起,道歉|apology ask beg favor forgive gesture meditate meditation pity regret sorry
woman_bowing|女生鞠躬|不好意思,对不起,道歉,静思|apology ask beg bow favor forgive gesture meditate meditation pity regret sorry
person_facepalming|捂脸|人,尴尬,恼怒,我的天哪,扶额,无语,难以置信,震惊|again bewilder disbelief exasperation facepalm no not oh omg shock smh
man_facepalming|男生捂脸|尴尬,恼怒,我的天哪,扶额,无奈,无语,男子捂脸,难以置信,震惊|again bewilder disbelief exasperation facepalm no not oh omg shock smh
woman_facepalming|女生捂脸|女子捂脸,尴尬,恼怒,我的天哪,扶额,无奈,无语,难以置信,震惊|again bewilder disbelief exasperation facepalm no not oh omg shock smh
person_shrugging|耸肩|不关心,不知道,人,天晓得,怀疑,我哪知,我猜的,无所谓,无视|doubt dunno guess idk ignorance indifference knows maybe shrug whatever who
man_shrugging|男生耸肩|不关心,不知道,天晓得,怀疑,我哪知,我猜的,无所谓,无视,男子耸肩|doubt dunno guess idk ignorance indifference knows maybe shrug whatever who
woman_shrugging|女生耸肩|不关心,不知道,天晓得,女子耸肩,怀疑,我哪知,我猜的,无所谓,无视|doubt dunno guess idk ignorance indifference knows maybe shrug whatever who
health_worker|卫生工作者|医生,护士,治疗师|doctor healthcare nurse therapist
man_health_worker|男医生|医护人员,护士,治疗师,男人,男治疗师|doctor healthcare nurse therapist
woman_health_worker|女医生|医护人员,女人,女治疗师,护士,治疗师|doctor healthcare nurse therapist
student|学生|毕业,毕业生|graduate
man_student|男学生|毕业|graduate
woman_student|女学生|毕业|graduate
teacher|老师|教师,教授|instructor lecturer professor
man_teacher|男老师|教师,教授|instructor lecturer professor
woman_teacher|女老师|教师,教授|instructor lecturer professor
judge|法官|法律|justice law scales
man_judge|男法官|正义,法律|justice law scales
woman_judge|女法官|正义,法律|justice law scales
farmer|农民|园丁|gardener rancher
man_farmer|农夫|农民,园丁,牧场主人,牧场工人,男|gardener rancher
woman_farmer|农妇|农民,园丁,女,牧场主人,牧场工|gardener rancher
cook|厨师|做饭,大厨|chef
man_cook|男厨师|做饭,大厨|chef
woman_cook|女厨师|做饭,大厨|chef
mechanic|技工|水管工,电工|electrician plumber tradesperson
man_mechanic|男技工|机械工,杂工,水管工,水管工人,电工|electrician plumber tradesperson
woman_mechanic|女技工|修理工,水电工,水管工,水管工人,电工|electrician plumber tradesperson
factory_worker|工人|工业,工厂,装配|assembly industrial
man_factory_worker|男工人|工业,工厂,组装工,装配|assembly industrial
woman_factory_worker|女工人|工业,工厂,装配|assembly industrial
office_worker|白领|商人,建筑师,经理|architect business manager white collar
man_office_worker|男白领|商人,建筑师,经理|architect business manager white collar
woman_office_worker|女白领|人物,商人,建筑师,经理|architect business manager white collar
scientist|科学家|化学家,工程学家,物理学家,生物学家|biologist chemist engineer mathematician physicist
man_scientist|男科学家|化学家,工程学家,工程师,数学家,物理学家,生物学家|biologist chemist engineer mathematician physicist
woman_scientist|女科学家|化学家,工程学家,工程师,数学家,物理学家,生物学家|biologist chemist engineer mathematician physicist
technologist|程序员|发明,开发人员,码农,软件|coder computer developer inventor software
man_technologist|男程序员|发明家,工程师,开发人员,码农,软件|coder computer developer inventor software
woman_technologist|女程序员|发明家,工程师,开发人员,码农,软件|coder computer developer inventor software
singer|歌手|摇滚歌手,明星,演员,艺人|actor entertainer rock rockstar star
man_singer|男歌手|摇滚歌手,明星,男演员,艺人|actor entertainer rock rockstar star
woman_singer|女歌手|摇滚歌手,明星,演员,艺人|actor entertainer rock rockstar star
artist|艺术家|画家|palette
man_artist|男艺术家|画家|palette
woman_artist|女艺术家|画家|palette
pilot|飞行员|飞机|plane
man_pilot|男飞行员|机长,飞机|plane
woman_pilot|女飞行员|机长,飞机|plane
astronaut|宇航员|火箭|rocket space
man_astronaut|男宇航员|宇宙,火箭,航天|rocket space
woman_astronaut|女宇航员|宇宙,火箭,航天|rocket space
firefighter|消防员|消防车|fire firetruck
man_firefighter|男消防员|救火,消防车|fire firetruck
woman_firefighter|女消防员|救火,消防车,火灾|fire firetruck
police_officer|警察|交警,传唤,公安,卧底,武警,法警,警官,警方,逮捕|apprehend arrest citation law over pulled undercover
man_police_officer|男警察|警官|apprehend arrest citation cop law over pulled undercover
woman_police_officer|女警察|交警,公安,卧底,武警,法警,警官,警方,逮捕|apprehend arrest citation cop law over pulled undercover
detective|侦探|特工,男,间谍|sleuth spy
man_detective|男侦探|间谍|
woman_detective|女侦探|特工,间谍|sleuth spy
guard|卫兵|伦敦,卫士,守卫,白金汉宫|buckingham helmet london palace
man_guard|男卫兵|卫士,守卫|buckingham helmet london palace
woman_guard|女卫兵|卫士,守卫|buckingham helmet london palace
ninja|忍者|人物,侠客,刺客,士兵,战斗,打斗,狡猾,秘密,隐藏,隐身|assassin fight fighter hidden person secret skills sly soldier stealth war
construction_worker|建筑工人|包工头,头盔,安全帽,工程师,建造,搬砖,改造|build fix hardhat hat man person rebuild remodel repair work
construction_worker_man|男建筑工人||build fix hardhat hat rebuild remodel repair work
construction_worker_woman|女建筑工人|头盔|build fix hardhat hat man rebuild remodel repair work
person_with_crown|戴王冠的人|君主,君威,国王,王后,王室,皇室,贵族|monarch noble regal royal royalty
prince|王子|皇家|crown fairy fairytale fantasy king royal royalty tale
princess|公主|皇冠,童话|crown fairy fairytale fantasy queen royal royalty tale
person_wearing_turban|戴头巾的人||
man_wearing_turban|戴头巾的男人||
woman_wearing_turban|戴头巾的女人|特本|
person_with_skullcap|戴瓜皮帽的人|人物,帽子|cap chinese guapi hat
woman_with_headscarf|带头饰的女人|头巾,希贾布,戴头巾的女人|bandana head hijab kerchief mantilla tichel
person_in_tuxedo|穿燕尾服的人|新郎,正式,男人,穿燕尾服的男人|formal wedding
man_in_tuxedo|穿礼服的男人||formal groom wedding
woman_in_tuxedo|穿礼服的女人||formal wedding
person_with_veil|戴头纱的人|婚礼,戴头纱的新娘,新娘,结婚|wedding
man_with_veil|戴头纱的男人||wedding
woman_with_veil|戴头纱的女人||bride wedding
pregnant_woman|孕妇|女人,怀孕,怀孕的女人|
pregnant_man|怀孕的男人|充满,吃撑,男子,腹部,臃肿|belly bloated full overeat
pregnant_person|怀孕的人|充满,吃撑,腹部,臃肿|belly bloated full overeat stuffed
breast_feeding|母乳喂养|乳房,哺乳,喂奶,婴儿|baby mom mother nursing woman
woman_feeding_baby|哺乳的女人|人物,保姆,喂养,妈咪,妈妈,婴儿,宝宝,母亲,爱|feed mom mother nanny newborn nursing
man_feeding_baby|哺乳的男人|人物,保姆,哺育,喂养,婴儿,宝宝,新生儿,爱,父亲,父子情,父爱|dad father feed nanny newborn nursing
person_feeding_baby|哺乳的人|人物,保姆,哺育,喂养,婴儿,宝宝,新生儿|feed nanny newborn nursing parent
baby_angel|小天使|儿童,孩子|church fairy fairytale fantasy tale
santa_claus|圣诞老人|圣诞节,节日|celebration christmas fairy fantasy father holiday merry tale xmas
mrs_claus|圣诞奶奶|圣诞节,节日|celebration christmas fairy fantasy holiday merry mother santa tale xmas
mx_claus|圣诞人|人物,圣诞帽,圣诞快乐,圣诞老人,圣诞老公公,节日|celebration christmas fairy fantasy holiday merry santa tale xmas
superhero|超级英雄|女英雄,女超人,好人,蝙蝠侠,超人,超能力|good hero superpower
man_superhero|男超级英雄|好人,男人,超能力|good hero superpower
woman_superhero|女超级英雄|女人,好人,超能力|good hero heroine superpower
supervillain|超级大坏蛋|人,大反派,恶魔,罪犯,超级恶棍,超能力,邪恶|bad criminal evil superpower villain
man_supervillain|男超级大坏蛋|男人,罪犯,超能力|bad criminal evil superpower villain
woman_supervillain|女超级大坏蛋|女人,罪犯,超能力|bad criminal evil superpower villain
mage|法师|召唤,女巫,女魔术师,巫师,智者,法术,男巫,男魔术师,魔咒,魔术师|fantasy magic play sorcerer sorceress sorcery spell summon witch wizard
man_mage|男法师|男巫,男魔术师|fantasy magic play sorcerer sorceress sorcery spell summon witch wizard
woman_mage|女法师|女巫,女魔术师|fantasy magic play sorcerer sorceress sorcery spell summon witch wizard
fairy|精灵|仙女,仙子,童话,翅膀|fairytale fantasy myth person pixie tale wings
man_fairy|仙人|仙男,天卫十五,天卫四,男精灵|fairytale fantasy myth oberon person pixie puck tale wings
woman_fairy|仙女|女精灵,妖精王后|fairytale fantasy myth person pixie tale titania wings
vampire|吸血鬼|万圣节,不死族,利牙,恐怖,毒牙,装扮服装,超自然|blood dracula fangs halloween scary supernatural teeth undead
man_vampire|男吸血鬼|男不死族|blood fangs halloween scary supernatural teeth undead
woman_vampire|女吸血鬼|女不死族|blood fangs halloween scary supernatural teeth undead
merperson|人鱼|三叉戟,民间传说,海妖,海底,海洋生物,童话|creature fairytale folklore ocean sea siren trident
merman|男人鱼|特里同|creature fairytale folklore neptune ocean poseidon sea siren trident triton
mermaid|美人鱼|女人鱼|creature fairytale folklore merwoman ocean sea siren trident
elf|小精灵|神秘,魔幻,魔法|elves enchantment fantasy folklore magic magical myth
man_elf|男小精灵|男性魔术|elves enchantment fantasy folklore magic magical myth
woman_elf|女小精灵|女性魔术|elves enchantment fantasy folklore magic magical myth
genie|妖怪|奇幻,愿望,擦拭神灯,杰尼,灯神,神灵,神秘,神话,精灵,镇尼|djinn fantasy jinn lamp myth rub wishes
man_genie|男妖怪|男神灵|djinn fantasy jinn lamp myth rub wishes
woman_genie|女妖怪|女神灵|djinn fantasy jinn lamp myth rub wishes
zombie|僵尸|万圣节,不死族,半死不活,吓人,行尸走肉|apocalypse dead halloween horror scary undead walking
man_zombie|男僵尸|男行尸走肉|apocalypse dead halloween horror scary undead walking
woman_zombie|女僵尸|女行尸走肉|apocalypse dead halloween horror scary undead walking
troll|穴居巨怪|幻想,怪兽,怪物,神话故事|fairy fantasy monster tale trolling
person_getting_massage|按摩|享受按摩的人,头痛,放松,水疗,治疗,紧张,缓解,美容,美容沙龙,面部|headache relax relaxing salon soothe spa tension therapy treatment
man_getting_massage|男生按摩|头痛|headache relax relaxing salon soothe spa tension therapy treatment
woman_getting_massage|女生按摩||headache relax relaxing salon soothe spa tension therapy treatment
person_getting_haircut|理发|剪头,发型,理发的人,美发,美容,美容沙龙,美容院,造型师|barber beauty chop cosmetology cut groom hair parlor shears style
man_getting_haircut|男生理发|剪头|barber beauty chop cosmetology cut groom hair parlor person shears style
woman_getting_haircut|女生理发|剪头|barber beauty chop cosmetology cut groom hair parlor person shears style
person_walking|行人|压马路,徒步,散步,昂首阔步,竞走,行走的人,走路,远足,闲逛|amble gait hike man pace pedestrian stride stroll walk
man_walking|男行人|徒步,走路|amble gait hike pace pedestrian stride stroll walk
woman_walking|女行人|徒步,漫步,缓行,走,走路,路人|amble gait hike man pace pedestrian stride stroll walk
person_standing|站立者|人物,站着,站着的人|stand
man_standing|站立的男人|站着|stand
woman_standing|站立的女人|站着|stand
person_kneeling|下跪者|跪下,跪坐|kneel knees
man_kneeling|跪下的男人|下跪,跪坐|kneel knees
woman_kneeling|跪下的女人|下跪,跪坐|kneel knees
person_with_white_cane|拄盲杖的人|无障碍|accessibility blind probing
man_with_white_cane|拄盲杖的男人|拐杖,无障碍,男子,盲人|accessibility blind
woman_with_white_cane|拄盲杖的女人|女性,拐杖,无障碍,盲人|accessibility blind
person_in_motorized_wheelchair|坐电动轮椅的人|无障碍|accessibility
man_in_motorized_wheelchair|坐电动轮椅的男人|无障碍,男子|accessibility
woman_in_motorized_wheelchair|坐电动轮椅的女人|女子,无障碍|accessibility
person_in_manual_wheelchair|坐手动轮椅的人|无障碍|accessibility
man_in_manual_wheelchair|坐手动轮椅的男人|无障碍,男子|accessibility
woman_in_manual_wheelchair|坐手动轮椅的女人|女子,无障碍|accessibility
person_running|跑步者|匆忙,向前冲,奔跑,快跑,赛跑,跑路,闪人,马拉松|fast hurry marathon move quick race racing run rush speed
man_running|男生跑步|马拉松|fast hurry marathon move quick race racing run rush speed
woman_running|女生跑步|冲刺,比赛,马拉松|fast hurry marathon move quick race racing run rush speed
woman_dancing|跳舞的女人|优雅,佛拉门戈,女舞者,探戈,舞者,萨尔萨舞|dance elegant festive flair flamenco groove let salsa tango
man_dancing|跳舞的男人|佛拉门戈,男舞者,舞者|dance dancer elegant festive flair flamenco groove let salsa tango
person_in_suit_levitating|西装革履的人|商务,正装,男|
people_with_bunny_ears|戴兔耳朵的人|兔子服,双人舞,双胞胎,同好,永远的好朋友,派对,灵魂伴侣,聚会,舞者,跳舞,闺蜜|bestie bff counterpart dancer double ear identical pair party partying soulmate twin twinsies
men_with_bunny_ears|兔先生|兔耳朵,同好,永远的好朋友,派对,男生派对,聚会,跳舞|bestie bff counterpart dancer double ear identical pair party partying people soulmate twin twinsies
women_with_bunny_ears|兔女郎|兔耳朵,女生派对,派对,聚会,跳舞|bestie bff counterpart dancer double ear identical pair party partying people soulmate twin twinsies
person_in_steamy_room|蒸房里的人|在桑拿间的人,放松,桑拿,桑拿浴,蒸气漫溢,蒸汽浴|day luxurious pamper relax sauna spa steam steambath unwind
man_in_steamy_room|蒸房里的男人|桑拿,男性桑拿|day luxurious pamper relax sauna spa steam steambath unwind
woman_in_steamy_room|蒸房里的女人|女性桑拿,桑拿|day luxurious pamper relax sauna spa steam steambath unwind
person_climbing|攀爬的人|向上爬的人,攀岩,攀岩者,爬山,登山,登山者|climb climber mountain rock scale up
man_climbing|攀爬的男人|登山者|climb climber mountain rock scale up
woman_climbing|攀爬的女人|登山者|climb climber mountain rock scale up
person_fencing|击剑选手|人,体育|fencer sword
horse_racing|赛马|三冠,赛马骑师,骑师,骑马|jockey racehorse riding sport
skier|滑雪的人||ski snow
snowboarder|滑雪板|单板,单板滑雪|ski snow snowboard sport
person_golfing|打高尔夫的人|pga,小鸟球,推杆进球,球,球座,球穴区,球童,职业高尔夫协会,运动|ball birdie caddy driving golf green pga putt range tee
man_golfing|男生打高尔夫||ball birdie caddy driving golf green pga putt range tee
woman_golfing|女生打高尔夫|高尔夫练球场|ball birdie caddy driving golf green pga putt range tee
person_surfing|冲浪|冲浪的人,波浪,海上运动,海洋,海滩,涌浪,网上冲浪,运动|beach ocean sport surf swell waves
man_surfing|男生冲浪||beach ocean sport surf surfer swell waves
woman_surfing|女生冲浪|海滩|beach ocean person sport surf surfer swell waves
person_rowing_boat|划艇|划桨,划船运动,木筏,河,泛舟湖上,湖,独木舟,船,钓鱼|canoe cruise fishing lake oar paddle raft river row rowboat
man_rowing_boat|男生划船|划艇|canoe cruise fishing lake oar paddle raft river row
woman_rowing_boat|女生划船|划艇|canoe cruise fishing lake oar paddle raft river row rowboat
person_swimming|游泳|游泳的人,自由泳,运动,铁人三项|freestyle sport swim swimmer triathlon
man_swimming|男生游泳||freestyle sport swim triathlon
woman_swimming|女生游泳||freestyle man sport swim swimmer triathlon
person_bouncing_ball|玩球|体育,全网无阻,打球,游戏,篮球,篮球运动员,罚球,运动,运球,锦标赛|athletic championship dribble net throw
man_bouncing_ball|男生玩球||athletic championship dribble net player throw
woman_bouncing_ball|女生玩球|女生打篮球,游戏,篮球|athletic championship dribble net player throw
person_lifting_weights|举重|举重的人,举重运动员,举铁,健美者,力量举重,杠铃,硬拉,训练,运动|barbell bodybuilder deadlift powerlifting weightlifter workout
man_lifting_weights|男生举重||barbell bodybuilder deadlift lifter powerlifting weightlifter workout
woman_lifting_weights|女生举重|训练|barbell bodybuilder deadlift lifter powerlifting weightlifter workout
person_biking|骑自行车|单车,脚踏车,自行车赛,自行车骑士,运动,骑单车,骑脚踏车者,骑自行车的人|bicycle bicyclist bike cycle cyclist riding sport
man_biking|男生骑自行车|单车,骑车|bicycle bike cycle cyclist riding sport
woman_biking|女生骑自行车|单车,女生骑车,骑车|bicycle bicyclist bike cycle cyclist riding sport
person_mountain_biking|骑山地车|体育竞技,单车,山地自行车,山地骑行的人,自行车,运动,骑山地车的人,骑自行车,骑自行车者|bicycle bicyclist bike cycle cyclist riding sport
man_mountain_biking|男生骑山地车|单车,自行车,骑山地车的人|bicycle bike cycle cyclist riding sport
woman_mountain_biking|女生骑山地车|单车,自行车,骑车|bicycle bicyclist bike cycle cyclist riding sport
person_cartwheeling|侧手翻|人,体操,体育,兴奋,快乐,杂技,活泼,翻筋斗|active cartwheel excited flip gymnastics happy somersault
man_cartwheeling|男生侧手翻|体操,兴奋,快乐,杂技,活泼,男子侧手翻,翻筋斗|active cartwheel excited flip gymnastics happy somersault
woman_cartwheeling|女生侧手翻|体操,兴奋,女子侧手翻,快乐,杂技,活泼,翻筋斗|active cartwheel excited flip gymnastics happy somersault
people_wrestling|摔跤选手|人,体育,对决,打架,搏斗,摔跤比赛,擂台争霸,运动|combat duel grapple ring tournament wrestle
men_wrestling|男生摔跤|对决,打架,搏斗,摔跤比赛,擂台争霸,男子摔跤,运动|combat duel grapple ring tournament wrestle
women_wrestling|女生摔跤|女子摔跤,对决,打架,搏斗,摔跤比赛,擂台争霸,运动|combat duel grapple ring tournament wrestle
person_playing_water_polo|水球|人,体育,水上足球,水上运动,游泳,马可波罗游戏|sport swimming waterpolo
man_playing_water_polo|男生玩水球|水上足球,水上运动,游泳,男子玩水球,马可波罗游戏|sport swimming waterpolo
woman_playing_water_polo|女生玩水球|女子玩水球,水上足球,水上运动,游泳,马可波罗游戏|sport swimming waterpolo
person_playing_handball|手球|人,体育,投,投球,抛,接球,犯规投球,运动,高球|athletics ball catch chuck hurl lob pitch sport throw toss
man_playing_handball|男生玩手球|墙手球|athletics ball catch chuck hurl lob pitch sport throw toss
woman_playing_handball|女生玩手球|女子玩手球,扔,投球,抛,接球,犯规投球,运动,高球|athletics ball catch chuck hurl lob pitch sport throw toss
person_juggling|抛接杂耍|一心多用,人,平衡,平衡艺术,抛接球,操纵,杂技,表演|act balance balancing handle juggle manage multitask skill
man_juggling|男生抛接杂耍|一心多用,平衡艺术,抛接球,操纵,杂技,男子,颠球|act balance balancing handle juggle manage multitask skill
woman_juggling|女生抛接杂耍|杂技,颠球|act balance balancing handle juggle manage multitask skill
person_in_lotus_position|盘腿的人|冥想,放松,沉思,瑜伽,盘腿而坐,禅,莲花坐的人|cross legged legs meditation peace relax serenity yoga yogi zen
man_in_lotus_position|盘腿的男人|和尚,瑜伽男|cross legged legs meditation peace relax serenity yoga yogi zen
woman_in_lotus_position|盘腿的女人|尼姑,比丘尼,瑜伽女|cross legged legs meditation peace relax serenity yoga yogi zen
person_taking_bath|洗澡的人|浴盆,浴缸,澡盆,盆浴|bathtub tub
person_in_bed|躺在床上的人|入睡,夜里,宾馆,晚安,酒店|bedtime good goodnight hotel nap night sleep tired zzz
people_holding_hands|手拉手的两个人|两个人手牵手,情侣,手牵手的人,握手,牵手|bae bestie bff couple dating flirt friends hand hold twins
women_holding_hands|手拉手的两个女人|好朋友,情侣,朋友|bae bestie bff couple dating flirt friends girls hand hold sisters twins
woman_and_man_holding_hands|手拉手的一男一女|情侣,相恋|bae bestie bff dating flirt friends hand hold twins
men_holding_hands|手拉手的两个男人|双子座,情侣,朋友,黄道十二宫|bae bestie bff boys brothers couple dating flirt friends hand hold twins
kiss|亲吻|宝贝,情侣,接吻,浪漫,约会|anniversary babe bae couple date dating heart love mwah person romance together xoxo
kiss_woman_man|亲吻: 女人男人|宝贝,情侣,接吻,浪漫,约会|anniversary babe bae couple date dating heart love mwah person romance together xoxo
kiss_man_man|亲吻: 男人男人|宝贝,情侣,接吻,浪漫,约会|anniversary babe bae couple date dating heart love mwah person romance together xoxo
kiss_woman_woman|亲吻: 女人女人|宝贝,情侣,接吻,浪漫,约会|anniversary babe bae couple date dating heart love mwah person romance together xoxo
couple_with_heart|情侣|恋爱,浪漫,红心,约会|anniversary babe bae dating kiss love person relationship romance together you
couple_with_heart_man_man|情侣: 男人男人|恋爱,浪漫,红心,约会|anniversary babe bae dating kiss love person relationship romance together you
couple_with_heart_woman_woman|情侣: 女人女人|恋爱,浪漫,红心,约会|anniversary babe bae dating kiss love person relationship romance together you
family_man_woman_boy|家庭: 男人女人男孩|亲子,父母和儿子|child
family_man_woman_girl|家庭: 男人女人女孩|亲子,父母和儿子|child
family_man_woman_girl_boy|家庭: 男人女人女孩男孩|亲子,父母和儿子|child
family_man_woman_boy_boy|家庭: 男人女人男孩男孩|亲子,父母和儿子|child
family_man_woman_girl_girl|家庭: 男人女人女孩女孩|亲子,父母和儿子|child
family_man_man_boy|家庭: 男人男人男孩|亲子,父母和儿子|child
family_man_man_girl|家庭: 男人男人女孩|亲子,父母和儿子|child
family_man_man_girl_boy|家庭: 男人男人女孩男孩|亲子,父母和儿子|child
family_man_man_boy_boy|家庭: 男人男人男孩男孩|亲子,父母和儿子|child
family_man_man_girl_girl|家庭: 男人男人女孩女孩|亲子,父母和儿子|child
family_woman_woman_boy|家庭: 女人女人男孩|亲子,父母和儿子|child
family_woman_woman_girl|家庭: 女人女人女孩|亲子,父母和儿子|child
family_woman_woman_girl_boy|家庭: 女人女人女孩男孩|亲子,父母和儿子|child
family_woman_woman_boy_boy|家庭: 女人女人男孩男孩|亲子,父母和儿子|child
family_woman_woman_girl_girl|家庭: 女人女人女孩女孩|亲子,父母和儿子|child
family_man_boy|家庭: 男人男孩|亲子,父母和儿子|child
family_man_boy_boy|家庭: 男人男孩男孩|亲子,父母和儿子|child
family_man_girl|家庭: 男人女孩|亲子,父母和儿子|child
family_man_girl_boy|家庭: 男人女孩男孩|亲子,父母和儿子|child
family_man_girl_girl|家庭: 男人女孩女孩|亲子,父母和儿子|child
family_woman_boy|家庭: 女人男孩|亲子,父母和儿子|child
family_woman_boy_boy|家庭: 女人男孩男孩|亲子,父母和儿子|child
family_woman_girl|家庭: 女人女孩|亲子,父母和儿子|child
family_woman_girl_boy|家庭: 女人女孩男孩|亲子,父母和儿子|child
family_woman_girl_girl|家庭: 女人女孩女孩|亲子,父母和儿子|child
speaking_head|说话|剪影,头,讲话|speak
bust_in_silhouette|人像|剪影,半身,半身像|mysterious shadow
busts_in_silhouette|双人像|剪影,半身,半身像,朋友|bff bust everyone friend friends people
people_hugging|人的拥抱|再见,友谊,告别,安慰,您好,感谢,抱抱,爱|comfort embrace farewell friendship goodbye hello hug love thanks
family|家庭|亲子,父母和儿子|child
family_adult_adult_child|一孩家庭|父母,独生子女|
family_adult_adult_child_child|二孩家庭|父母,非独生子女|
family_adult_child|单亲一孩家庭|孩子|
family_adult_child_child|单亲二孩家庭|孩子|
footprints|脚印|在路上,赤脚,足迹|barefoot clothing footprint omw print walk
fingerprint|指纹|侦探,印迹,安全,犯罪,痕迹,神秘,线索,身份,鉴证|clue crime detective forensics identity mystery print safety trace
monkey_face|猴头|动物,猴子|animal banana
monkey|猴子||animal banana
gorilla|大猩猩|动物|animal
orangutan|红毛猩猩|动物,猴,猴子,猿|animal ape monkey
dog_face|狗脸|宠物,小狗,汪星人|adorbs animal pet puppies puppy
dog|狗|动物,宠物,汪星人|animal animals dogs pet
guide_dog|导盲犬|指引,无障碍,盲人|accessibility animal blind
service_dog|服务犬|工作犬,无障碍,狗,辅助|accessibility animal assistance
poodle|贵宾犬|卷毛狗,毛茸茸,狗|animal dog fluffy
wolf|狼|头|animal
fox|狐狸|动物,头,狐狸的脸|animal
raccoon|浣熊|动物,好奇,淘气,狡猾|animal curious sly
cat_face|猫脸|宠物,猫咪|animal kitten kitty pet
cat|猫|宠物|animal animals cats kitten pet
black_cat|黑猫|万圣节,不吉利,动物,喵,喵星人,猫科,黑色|animal feline halloween meow unlucky
lion|狮子|黄道十二宫|alpha animal leo mane order rawr roar safari strong zodiac
tiger_face|老虎头|森林之王|animal big cat predator
tiger|老虎|动物园|animal big cat predator zoo
leopard|豹子|动物,猎豹|animal big cat predator zoo
horse_face|马头|盛装舞步|animal dressage equine farm horses
moose|驼鹿|动物,哺乳动物,鹿角,麋鹿|alces animal antlers elk mammal
donkey|驴|倔强,动物,哺乳动物,固执的,犟,骡,骡子|animal ass burro hinny mammal mule stubborn
horse|马|动物,比赛|animal equestrian farm racing
unicorn|独角兽|头|
zebra|斑马|条纹|animal stripe
deer|鹿|动物|animal
bison|大野牛|动物,欧洲野牛,水牛,牦牛,畜群|animal buffalo herd wisent
cow_face|奶牛头|乳牛,母牛|animal farm milk moo
ox|公牛|金牛座,黄道十二宫|animal animals bull farm taurus zodiac
water_buffalo|水牛||animal zoo
cow|奶牛|乳牛|animal animals farm milk moo
pig_face|猪头|八戒|animal bacon farm pork
pig|猪|培根|animal bacon farm pork sow
boar|野猪|动物|animal pig
pig_nose|猪鼻子|闻|animal farm smell snout
ram|公羊|白羊座,雄性,黄道十二宫|animal aries horns male sheep zodiac zoo
ewe|母羊|咩,毛茸茸,绵羊,羊毛,雌性|animal baa farm female fluffy lamb wool
goat|山羊|摩羯座,黄道十二宫|animal capricorn farm milk zodiac
camel|骆驼|单峰,单峰驼,沙漠,驼峰|animal desert hump one
two_hump_camel|双峰骆驼|沙漠|animal bactrian desert
llama|美洲鸵|动物,原驼,小羊驼,无峰驼,羊毛,羊驼,骆马|alpaca animal guanaco vicu wool
giraffe|长颈鹿|斑点|animal spots
elephant|大象|动物|animal
mammoth|猛犸|动物,大型,有绒毛的,灭绝,长毛象,长牙|animal extinction large tusk wooly
rhinoceros|犀牛|动物|animal
hippopotamus|河马|动物|animal hippo
mouse_face|老鼠头||animal
mouse|老鼠|耗子|animal animals
rat|耗子|鼠|animal
hamster|仓鼠|啮齿,头,宠物|animal pet
rabbit_face|兔子头|兔宝宝,宠物|animal bunny pet
rabbit|兔子|动物|animal bunny pet
chipmunk|松鼠|花栗鼠,金花鼠|animal squirrel
beaver|海狸|动物,大板牙,母畜|animal dam teeth
hedgehog|刺猬|多刺|animal spiny
bat|蝙蝠|吸血鬼|animal vampire
bear|熊|低吼,头|animal grizzly growl honey
polar_bear|北极熊|白色|animal arctic white
koala|考拉|动物,有袋类动物,树袋熊,澳大利亚|animal australia bear down marsupial under
panda|熊猫|头,猫熊,猫熊脸,胖达|animal bamboo
sloth|树懒|慢,爬树,迟缓|lazy slow
otter|水獭|动物,好玩,捕鱼,爱开玩笑,鼬|animal fishing playful
skunk|臭鼬|熏|animal stink
kangaroo|袋鼠|动物,有袋目动物,有袋类动物,澳洲,跳,跳跃|animal joey jump marsupial
badger|獾|动物,打扰,纠缠|animal honey pester
paw_prints|爪印|爪子,足迹|feet paws print
turkey|火鸡|感恩节|bird gobble thanksgiving
chicken|鸡|动物|animal bird ornithology
rooster|公鸡|动物|animal bird ornithology
hatching_chick|小鸡破壳||animal baby bird egg
baby_chick|小鸡||animal bird ornithology
front_facing_baby_chick|正面朝向的小鸡||animal bird newborn ornithology
bird|鸟|动物,鸟类学|animal ornithology
penguin|企鹅|南极,南极洲|animal antarctica bird ornithology
dove|鸽|和平,和平象征,飞翔,鸟|bird fly ornithology
eagle|鹰|鸟|animal bird ornithology
duck|鸭子|鸟|animal bird ornithology
swan|天鹅|丑小鸭,动物,鸟|animal bird cygnet duckling ornithology ugly
owl|猫头鹰|睿智,鸟|animal bird ornithology wise
dodo|渡渡鸟|动物,灭绝|animal bird extinction large ornithology
feather|羽毛|轻,飞,鸟|bird flight light plumage
flamingo|火烈鸟|华丽,热带,红鹳,艳丽|animal bird flamboyant ornithology tropical
peacock|孔雀|卖弄,招摇,色彩缤纷,骄傲,鸟|animal bird colorful ornithology ostentatious peahen pretty proud
parrot|鹦鹉|剽窃,模仿,说话,鸟|animal bird ornithology pirate talk
wing|翅膀|升天,天使,天使的,天堂的,神话,翱翔,飞翔,飞行,鸟|angelic ascend aviation bird fly flying heavenly mythology soar
black_bird|黑色的鸟|乌鸦,动物,喙,渡鸦,秃鼻乌鸦,老鸦,鸦叫声,鸦科|animal beak caw corvid crow ornithology raven rook
goose|鹅|傻,傻瓜,动物,嘎嘎叫声,家禽,鸟,鸣叫,鸭子,鸭群|animal bird duck flock fowl gaggle gander geese honk ornithology silly
phoenix|凤凰|不朽,不死鸟,东山再起,凤凰传奇,幻兽,幻想,浴火重生,火鸟,灵魂转世,神奇动物,重生,重获新生|ascend ascension emerge fantasy firebird glory immortal rebirth reincarnation reinvent renewal revival revive rise transform
frog|青蛙|动物,头|animal
crocodile|鳄鱼||animal zoo
turtle|龟||animal terrapin tortoise
lizard|蜥蜴|爬行动物|animal reptile
snake|蛇|持票人,狡猾的人,蛇夫座,黄道十二宫|animal bearer ophiuchus serpent zodiac
dragon_face|龙头|神话,童话|animal fairy fairytale tale
dragon|龙|中国,权力的游戏|animal fairy fairytale knights tale
sauropod|蜥蜴类|万龙属,恐龙,梁龙,腕龙,雷龙|brachiosaurus brontosaurus dinosaur diplodocus
t_rex|霸王龙|恐龙,暴龙,暴龙君主|dinosaur tyrannosaurus
spouting_whale|喷水的鲸||animal beach ocean
whale|鲸鱼||animal beach ocean
dolphin|海豚|鸭脚板|animal beach flipper ocean
seal|海豹|动物,海洋,海狮|animal lion ocean sea
fish|鱼|双鱼座,星座,黄道十二宫|animal dinner fishes fishing pisces zodiac
tropical_fish|热带鱼||animal fishes
blowfish|河豚|鱼|animal fish
shark|鲨鱼||animal fish
octopus|章鱼|八爪|animal creature ocean
spiral_shell|海螺|螺旋|animal beach conch sea
coral|珊瑚|气候变化,海洋,礁|change climate ocean reef sea
jellyfish|水母|刺毛,动物,发光,哎哟,无脊椎动物,有刺动物,果冻,水族馆,浮游生物,海洋,海洋生物,海蜇,触手|animal aquarium burn invertebrate jelly life marine ocean ouch plankton sea sting stinger tentacles
crab|蟹|巨蟹座,黄道十二宫|cancer zodiac
lobster|龙虾|浓汤,海鲜,贝类浓汤,钳,鳌|animal bisque claws seafood
shrimp|虾|甲壳,贝类水产,食物|food shellfish small
squid|乌贼|软体动物,食物,鱿鱼,墨鱼|animal food mollusk
oyster|牡蛎|海鲜,珍珠,生蚝|diving pearl
snail|蜗牛|法国蜗牛|animal escargot garden nature slug
butterfly|蝴蝶|昆虫,漂亮,美丽|insect pretty
bug|毛毛虫|昆虫|animal garden insect
ant|蚂蚁||animal garden insect
honeybee|蜜蜂|勤劳,昆虫,蜂蜜|animal bumblebee honey insect nature spring
beetle|甲虫|动物,昆虫,虫子|animal bug insect
lady_beetle|瓢虫|昆虫,母|animal garden insect ladybird ladybug nature
cricket|蟋蟀|昆虫,蚱蜢,蛐蛐|animal bug grasshopper insect orthoptera
cockroach|蟑螂|动物,害虫,小强,昆虫,虫子|animal insect pest roach
spider|蜘蛛|昆虫|animal insect
spider_web|蜘蛛网||
scorpion|蝎子|天蝎宫,天蝎座,黄道十二宫|scorpio scorpius zodiac
mosquito|蚊子|发烧,发热,昆虫,疟疾,疾病,病,病毒|bite disease fever insect malaria pest virus
fly|苍蝇|动物,害虫,疾病,腐烂,虫子,蛆|animal disease insect maggot pest rotting
worm|蠕虫|动物,寄生虫,环节动物,蚯蚓|animal annelid earthworm parasite
microbe|细菌|变形虫,病毒,科学,阿米巴|amoeba bacteria science virus
bouquet|花束|周年纪念,生日,罗曼史,鲜花|anniversary birthday date flower love plant romance
cherry_blossom|樱花||flower plant spring springtime
white_flower|白花||
lotus|莲花|佛教,印度教,幽静,恬静,纯洁,花朵|beauty buddhism calm flower hinduism peace purity serenity
rosette|圆形花饰|光荣花,植物,花圈|plant
rose|玫瑰|优雅,花|beauty elegant flower love plant red valentine
wilted_flower|枯萎的花|凋谢|dying
hibiscus|芙蓉|木槿,植物,花|flower plant
sunflower|向日葵|太阳,太阳花,花|flower outdoors plant sun
blossom|开花|蒲公英|buttercup dandelion flower plant
tulip|郁金香|开花,花|blossom flower growth plant
hyacinth|风信子|春天,植物,灌木,矢车菊,紫丁香,紫罗兰,紫色,羽扇豆,花,花朵,蓝帽花,薰衣草,金鱼草,靛蓝|bloom bluebonnet flower indigo lavender lilac lupine plant purple shrub snapdragon spring violet
seedling|幼苗|发芽,芽|plant sapling sprout young
potted_plant|盆栽植物|培育,房子,枯燥,生长,盆景,花盆|decor grow house nurturing pot
evergreen_tree|松树|圣诞树,常青树|christmas forest pine
deciduous_tree|落叶树|落叶植物|forest green habitat shedding
palm_tree|棕榈树|热带|beach plant tropical
cactus|仙人掌|干旱,植物,沙漠|desert drought nature plant
sheaf_of_rice|稻子|米,粮食,谷物|grain grains plant
herb|药草|草药,香草|leaf plant
shamrock|三叶草|爱尔兰,苜蓿,酢浆草|irish plant
four_leaf_clover|四叶草|幸运,爱尔兰的|irish lucky plant
maple_leaf|枫叶|树叶,秋叶,落叶|falling
fallen_leaf|落叶|秋|autumn fall falling
leaf_fluttering_in_wind|风吹叶落|叶子,树叶,随风飘舞|blow flutter
empty_nest|空巢|家,树枝,筑巢,鸟巢|branch home nesting
nest_with_eggs|有蛋的巢|树枝,筑巢,鸟,鸟巢,鸟蛋|bird branch egg nesting
mushroom|蘑菇|毒蕈,真菌|fungus toadstool
leafless_tree|无叶树|冬天,冬季,干旱,木,树干,树枝,死,秃,荒芜|bare barren branches dead drought trunk winter wood
grapes|葡萄|水果|dionysus fruit grape
melon|甜瓜|哈密瓜,水果,蜜瓜,香瓜|cantaloupe fruit
watermelon|西瓜|水果|fruit
tangerine|橘子|柑桔,柑橘,桔子,水果,油桃,维他命 C|citrus fruit nectarine orange vitamin
lemon|柠檬|柑橘,水果,酸|citrus fruit sour
lime|青柠|柑橘属,橘属,水果,清爽,热带,绿色,莫吉托,调味汁,酸味酒精饮料,酸橙,酸橙派,酸爽|acidity citrus cocktail fruit garnish key margarita mojito refreshing salsa sour tangy tequila tropical zest
banana|香蕉|水果,钾|fruit potassium
pineapple|菠萝|水果,热带|colada fruit pina tropical
mango|芒果|水果,热带,食物|food fruit tropical
red_apple|红苹果|健康,水果,熟,食物|diet food fruit health ripe
green_apple|青苹果|水果|fruit
pear|梨|水果|fruit
peach|桃|水果|fruit
cherries|樱桃|水果|berries cherry fruit red
strawberry|草莓|水果,浆果|berry fruit
blueberries|蓝莓|水果,浆果,越桔,食物|berries berry bilberry blue blueberry food fruit
kiwi_fruit|猕猴桃|奇异果,水果,食物|food
tomato|西红柿|水果,番茄,蔬菜|food fruit vegetable
olive|橄榄|食物|food
coconut|椰子|棕榈,菠萝椰子兰姆酒|colada palm pi
avocado|鳄梨|水果,牛油果,酪梨,食物,黄油果|food fruit
eggplant|茄子|蔬菜|aubergine vegetable
potato|土豆|蔬菜,食物,马铃薯|food vegetable
carrot|胡萝卜|蔬菜,食物|food vegetable
ear_of_corn|玉米|农作物,包谷,苞米|crops farm maize maze
hot_pepper|红辣椒||
bell_pepper|灯笼椒|蔬菜,辣椒,青椒,食物|capsicum food vegetable
cucumber|黄瓜|泡菜,腌菜,蔬菜,食物|food pickle vegetable
leafy_green|绿叶蔬菜|卷心菜,圆白菜,小白菜,甘蓝,生菜,羽衣甘蓝,色拉,莴苣|bok burgers cabbage choy kale lettuce salad
broccoli|西兰花|甘蓝,野生卷心菜|cabbage wild
garlic|蒜|佐料,调味|flavoring
onion|洋葱|佐料,调味|flavoring
peanuts|花生|坚果,蔬菜,食物|food nut peanut vegetable
beans|豆|肾,食物|food kidney legume small
chestnut|栗子|杏仁|almond plant
ginger_root|姜|健康,啤酒,天然,根,根汁啤酒,根茎,草药,香料|beer health herb natural spice
pea_pod|豌豆荚|大豆,毛豆,素食者,蔬菜,豆类,豆茎,黄豆|beans beanstalk edamame legume soybean vegetable veggie
brown_mushroom|褐色蘑菇|披萨配料,拖沓,无聊,棕色,植物,素食,素食主义者,自然,菌类,蔬菜,褐菇,食物|food fungi fungus nature pizza portobello shiitake shroom spore sprout toppings truffle vegetable vegetarian veggie
root_vegetable|根菜|甜菜,素食,色拉,芜菁,菜园,萝卜,蔬菜,食物|beet food garden radish salad turnip vegetarian
bread|面包|一条面包,全麦面包,小麦,淀粉,谷类,食物,餐厅|carbs food grain loaf restaurant toast wheat
croissant|羊角面包|新月形面包,法式,牛角面包,食物|bread breakfast crescent food french roll
baguette_bread|法式长棍面包|法式长条面包,食物|food french
flatbread|扁面包|圆盘状烤饼,玉米饼,皮塔饼,薄脆饼,面饼,食物|arepa bread food gordita lavash naan pita
pretzel|椒盐卷饼|弯曲,扭曲食品,盘绕,缠绕,错综复杂|convoluted twisted
bagel|面包圈|奶酪酱,早餐,烘烤食品,贝果|bakery bread breakfast schmear
pancakes|烙饼|煎饼,薄煎饼,薄饼,食物|breakfast cr pe food hotcake pancake
waffle|华夫饼|松饼,格子饼,点心,烤,甜点,窝夫饼|breakfast indecisive iron
cheese_wedge|芝士|奶酪,起司|
meat_on_bone|排骨|带骨的肉,肉|
poultry_leg|家禽的腿|火鸡,饿,骨,鸡肉,鸡腿|bone chicken drumstick hungry turkey
cut_of_meat|肉块|排骨,牛排,猪排,红肉,羊排,肉排|chop lambchop porkchop red steak
bacon|培根|烟肉,熏肉,肉,背肯,食物|breakfast food meat
hamburger|汉堡|吃,速食,食物,饿|burger eat fast food hungry
french_fries|薯条|快餐,油炸,食物|fast food
pizza|披萨|一片比萨,比萨,比萨饼,起司,辣味香肠,食物,饿|cheese food hungry pepperoni slice
hot_dog|热狗|香肠|frankfurter sausage
sandwich|三明治|面包|bread
taco|墨西哥卷饼|玉米卷饼,墨西哥玉米卷|mexican
burrito|墨西哥玉米煎饼|卷饼,墨西哥卷饼|mexican wrap
tamale|墨西哥粽子|巴西粽,食物,墨西哥饼|food mexican pamonha wrapped
stuffed_flatbread|夹心饼|大饼,沙拉三明治,炸豆丸子,烤肉串,肉夹馍,食物|falafel food gyro kebab
falafel|炸豆丸子|中东蔬菜球,油炸鹰嘴豆饼,肉丸,鹰嘴豆|chickpea meatball
egg|蛋|食物|breakfast food
cooking|煎蛋|一面老一面嫩的煎蛋,做菜,只煎一面老,平底锅,早餐,食堂|breakfast easy fry frying over pan restaurant side sunny up
shallow_pan_of_food|装有食物的浅底锅|平底锅,炖菜,炖锅,煎锅,西班牙海鲜饭|casserole paella
pot_of_food|一锅食物|炖菜|soup
fondue|奶酪火锅|奶酪锅,巧克力,煮,煲汤,瑞士,融化,食物|cheese chocolate food melted pot ski
bowl_with_spoon|碗勺|早餐,燕麦,燕麦粥,碗中汤匙,碗和汤匙,稀饭,粥,谷物|breakfast cereal congee oatmeal porridge
green_salad|绿色沙拉|绿色蔬菜,食物|food
popcorn|爆米花|看电影|corn movie pop
butter|黄油|乳制品,牛奶|dairy
salt|盐|佐料瓶,味道,咸,火大,调味品,调味料|condiment flavor mad salty shaker taste upset
canned_food|罐头食品||can
bento_box|盒饭|便当,便当盒,食物|food
rice_cracker|米饼|米果,食物|food
rice_ball|饭团|日式饭团,日本,米,食物|food japanese
cooked_rice|米饭|主食,食物|food
curry_rice|咖喱饭|食物|food
steaming_bowl|面条|拉面,河粉,热气腾腾,热气腾腾面碗,碗,筷子,食物|chopsticks food noodle pho soup
spaghetti|意粉|意大利面,意面,肉丸,食物,餐厅|food meatballs pasta restaurant
roasted_sweet_potato|烤红薯|地瓜,烤地瓜,食物|food
oden|关东煮|串,卡博,海鲜,食物,餐馆|food kebab restaurant seafood skewer stick
sushi|寿司|食物|food
fried_shrimp|天妇罗|对虾,油炸,炸虾,虾|prawn tempura
fish_cake_with_swirl|鱼板|鱼饼|food pastry restaurant
moon_cake|月饼|中秋节,秋,秋天,节日|autumn festival yu ng
dango|团子|串,和果子,日本,甜点,糖葫芦|dessert japanese skewer stick sweet
dumpling|饺子|恩潘纳达,水饺,波兰饺子,煎饺|empanada gy za jiaozi pierogi potsticker
fortune_cookie|幸运饼干|签餅,算命,预言|prophecy
takeout_box|外卖盒|中式外卖,外卖包装,外卖桶,外卖餐盒,牡蛎桶,盒饭,筷子,送餐,送餐服务|chopsticks delivery food oyster pail
soft_ice_cream|圆筒冰激凌|冰淇淋,圆筒冰淇淋,甜,甜点,霜淇淋,食物|dessert food restaurant serve sweet
shaved_ice|刨冰|冰沙,沙冰,甜,甜点,餐馆|dessert restaurant sweet
ice_cream|冰淇淋|冰激凌,奶油,甜,甜点,雪糕|dessert food restaurant sweet
doughnut|甜甜圈|甜点,食物|breakfast dessert donut food sweet
cookie|饼干|巧克力片,曲奇,曲奇饼,甜点|chip chocolate dessert sweet
birthday_cake|生日蛋糕|庆祝,甜,甜点,生日快乐,糕点|bday celebration dessert happy pastry sweet
shortcake|水果蛋糕|一片蛋糕,奶油,奶油酥饼,甜点,糕点|dessert pastry slice sweet
cupcake|纸杯蛋糕|烘焙食品,甜点,请客,面包店|bakery dessert sprinkles sugar sweet treat
pie|派|一片派,南瓜派,水果派,油酥点心,糕点,肉排,苹果派,馅|apple filling fruit meat pastry pumpkin slice
chocolate_bar|巧克力|万圣节,甜,甜品,甜点,糖果|candy dessert halloween sweet tooth
candy|糖|万圣节,嗜甜食,爱吃甜食,甜,甜点,糖果纸,蛀牙,餐馆|cavities dessert halloween restaurant sweet tooth wrapper
lollipop|棒棒糖|果子,甜,糖果|candy dessert food restaurant sweet
custard|奶黄|卡士达,甜点,蛋奶冻,蛋奶沙司|dessert pudding sweet
honey_pot|蜂蜜|小熊维尼,桶,甜,蜜罐|barrel bear food honeypot jar sweet
baby_bottle|奶瓶|婴儿,新生儿|babies birth born drink infant milk newborn
glass_of_milk|一杯奶|喝,牛奶|drink
hot_beverage|热饮|咖啡,早晨,星巴克,热气腾腾,茶,饮料|cafe caffeine chai drink morning steaming tea
teapot|茶壶|冲泡,食物|brew drink food pot tea
teacup_without_handle|热茶|乌龙茶,无柄茶杯,杯,没有把手的茶杯,热饮,茶杯,饮料|beverage cup drink oolong
sake|清酒|喝酒,瓶,酒吧,酒杯,饮料|bar beverage bottle cup drink restaurant
bottle_with_popping_cork|开香槟|喝酒,庆祝,木塞,瓶子,砰,砰木塞的瓶子|bar drink
wine_glass|葡萄酒|俱乐部,喝酒,酒吧,酒杯,饮料|alcohol bar beverage booze club drink drinking drinks restaurant
cocktail_glass|鸡尾酒|俱乐部,喝酒,杯,玻璃杯,酒吧,马丁尼|alcohol bar booze club drink drinking drinks mad martini men
tropical_drink|热带水果饮料|俱乐部,喝酒,热带饮料,酒,酒吧,鸡尾酒|alcohol bar booze club cocktail drinking drinks drunk mai party tai tropics
beer_mug|啤酒|喝酒,杯,酒吧|alcohol ale bar booze drink drinking drinks octoberfest oktoberfest pint stein summer
clinking_beer_mugs|干杯|啤酒,喝酒,碰杯,酒,酒吧|alcohol bar booze bottoms cheers clink drinking drinks
clinking_glasses|碰杯|喝,干杯,庆祝|celebrate clink drink glass
tumbler_glass|平底杯|一杯威士忌,威士忌,平底无脚杯,玻璃杯,酒,随行杯|liquor scotch shot whiskey whisky
pouring_liquid|倾倒液体|倒出,洒出,流出,玻璃杯,碰倒,空,饮料|accident drink empty glass oops pour spill water
cup_with_straw|带吸管杯|带吸管的杯子,果汁,水,汽水,苏打,苏打饮料,软饮料,麦乳精饮料|drink juice malt soda soft water
bubble_tea|珍珠奶茶|泡泡,牛奶,茶饮,饮料|boba food milk pearl
beverage_box|饮料盒|吸管,果汁,果汁盒,甜味,盒装|juice straw sweet
mate|马黛茶|饮料|drink
ice|冰块|冰冷,冰山,冷,冷却,冷饮|cold iceberg
chopsticks|筷子|箸|hashi jeotgarak kuaizi
fork_and_knife_with_plate|餐具|做菜,刀,刀叉与盘,叉,晚餐,烹饪,盘,西餐|cooking dinner eat
fork_and_knife|刀叉|中餐,午餐,吃,吃早餐,吃饭,好吃,早餐,晚餐,烹调,西餐,餐具,饿了|breakfast breaky cooking cutlery delicious dinner eat feed food hungry lunch restaurant yum yummy
spoon|匙|勺,勺子,调羹,餐具|eat tableware
kitchen_knife|菜刀|主厨,武器,烹饪|chef cooking tool weapon
jar|罐|容器,瓶子,空,空瓶,调味品,贮藏,酱|condiment container empty nothing sauce store
amphora|双耳瓶|壶,水瓶,罐|aquarius cooking drink jug tool weapon zodiac
globe_showing_europe_africa|地球上的欧洲非洲|世界|world
globe_showing_americas|地球上的美洲|世界,全球|world
globe_showing_asia_australia|地球上的亚洲澳洲|世界,亚澳,全球|world
globe_with_meridians|带经纬线的地球|世界,全球,子午线,经线|earth internet web world worldwide
world_map|世界地图||
map_of_japan|日本地图||
compass|指南针|定向,导航,方向,磁性,罗盘|direction magnetic navigation orienteering
snow_capped_mountain|雪山|冷,泠,雪封山头,雪顶|cold
mountain|山|峰|
volcano|火山|喷发,大自然,爆发|eruption mountain nature
mount_fuji|富士山|大自然|mountain nature
camping|露营|帐篷|
beach_with_umbrella|沙滩伞|有伞的海滩,海滩,阳伞|
desert|沙漠|荒漠|
desert_island|无人荒岛|沙滩孤岛,沙漠|
national_park|国家公园|自然,风景|
stadium|体育馆|竞技场|
classical_building|古典建筑|古建筑|
building_construction|施工|兴建,建筑施工|crane
brick|砖|墙,砂浆,黏土|bricks clay mortar wall
rock|岩石|固体,坚不可摧,巨石,石头|boulder heavy solid stone tough
wood|木头|原木,圆木,木材,木桩|log lumber timber
hut|小屋|圆屋,家,茅屋,蒙古包|home house roundhouse shelter yurt
houses|房屋建筑|住宅,小区,房子|
derelict_house|废墟|废屋,荒宅,荒废,鬼屋|home
house|房子|住家,家,乡村家园,建筑,心之所在,房屋,郊区|building country heart home ranch settle simple suburban suburbia where
house_with_garden|别墅|住家,家,乡村家园,庭院,庭院居家,建筑,心之所在,房子,花园,郊区|building country heart home ranch settle simple suburban suburbia where
office_building|办公楼|写字楼,建筑|city cubical job
japanese_post_office|日本邮局|建筑,邮便|building
post_office|邮局|建筑,欧洲,欧洲邮局|building
hospital|医院|医生,医药,建筑,看病|building doctor medicine
bank|银行|建筑|building
hotel|酒店|建筑,旅馆|building
love_hotel|情人酒店|建筑,情人旅馆,情侣酒店,旅馆|building
convenience_store|便利店|24 小时,商店,建筑|24 building hours
school|学校|建筑,教学楼|building
department_store|商场|建筑,百货公司,百货商城,百货商店|building
factory|工厂|建筑|building
japanese_castle|日本城堡|建筑|building
castle|欧洲城堡|建筑|building
wedding|婚礼|教堂,浪漫,结婚|chapel hitched nuptials romance
tokyo_tower|东京塔||
statue_of_liberty|自由女神像|塑像,纽约,雕塑|new ny nyc york
church|教堂|基督,基督教,宗教|bless chapel christian cross religion
mosque|清真寺|伊斯兰,宗教,穆斯林|islam masjid muslim religion
hindu_temple|印度寺庙|佛寺,佛教,寺院,庙宇|
synagogue|犹太教堂|会堂,宗教|jew jewish judaism religion temple
shinto_shrine|神社|宗教,日本,神道教|religion
kaaba|克尔白|伊斯兰,天房,宗教,穆斯林|hajj islam muslim religion umrah
fountain|喷泉||
tent|帐篷|露营|camping
foggy|有雾|霾|fog
night_with_stars|夜晚|星空,晚上|star
cityscape|城市风光|都市,都市景观,高楼大厦|city
sunrise_over_mountains|山顶日出|太阳,早晨,清晨|morning sun
sunrise|日出|大自然,太阳,早晨,清晨|morning nature sun
cityscape_at_dusk|城市黄昏|夜晚,日落,都市|building evening landscape sun
sunset|日落|夕阳|building dusk sun
bridge_at_night|夜幕下的桥|晚上|
hot_springs|温泉|水,热气腾腾,蒸汽|steaming
carousel_horse|旋转木马|游乐园|entertainment
playground_slide|游乐场滑梯|游乐园,玩,玩耍|amusement park play playing sliding theme
ferris_wheel|摩天轮|游乐园|amusement park theme
roller_coaster|过山车|游乐园|amusement park theme
barber_pole|理发店|旋转,柱,理发师,理发店旋转彩柱|cut fresh haircut shave
circus_tent|马戏团帐篷||
locomotive|蒸汽火车|守车,旅行,火车头,蒸汽车头,铁路|caboose engine railway train trains travel
railway_car|轨道车|旅行,电车,铁路|electric train tram travel trolleybus
high_speed_train|高速列车|动车,新干线,火车,速度,高铁|railway shinkansen
bullet_train|子弹头高速列车|动车,子弹列车,新干线,火车,高铁|high speed nose railway shinkansen travel
train|火车|到站,呜呜,铁路|arrived choo railway
metro|地铁|捷运|subway travel
light_rail|轻轨|到站,单轨电车,火车|arrived monorail railway
station|车站|地铁,捷运,火车,铁路|railway train
tram|路面电车|捷运|trolleybus
monorail|单轨|单轨电车,火车|vehicle
mountain_railway|山区铁路|山地铁路,火车|car trip
tram_car|有轨电车|轨道|bus trolley trolleybus
bus|公交车|公共汽车,大巴|school vehicle
oncoming_bus|迎面驶来的公交车|公共汽车,大巴|cars
trolleybus|无轨电车|公共汽车|bus tram trolley
minibus|小巴|公共汽车,开车,移动房车|bus drive van vehicle
ambulance|救护车|急救,车辆|emergency vehicle
fire_engine|消防车|救火车,火灾|truck
police_car|警车|檀岛警騎,汽车,警察,巡逻|cops patrol
oncoming_police_car|迎面驶来的警车|汽车,警察|
taxi|出租车|小黄,开车,汽车,的士,计程车|cab cabbie car drive vehicle yellow
oncoming_taxi|迎面驶来的出租车|优步,叫车,小黄,开车,的士|cab cabbie cars drove hail yellow
automobile|汽车|开车,轿车|driving vehicle
oncoming_automobile|迎面驶来的汽车|开车,轿车,迎面而来|car cars drove vehicle
sport_utility_vehicle|运动型多用途车|SUV,休旅车,休闲车,开车,房车,汽车,车辆,轿车,驾驶|drive recreational sportutility
pickup_truck|敞蓬小型载货卡车|交通工具,汽车,皮卡|automobile car flatbed pick up transportation
delivery_truck|货车|卡车,开车,送货|car drive vehicle
articulated_lorry|铰接式货车|卡车,拖车,搬运,铰接式卡车|car drive move semi truck vehicle
tractor|拖拉机||vehicle
racing_car|赛车|汽车,疾驰,跑车|zoom
motorcycle|摩托车|赛车|
motor_scooter|小型摩托车|踏板车|
manual_wheelchair|手动轮椅|无障碍|accessibility
motorized_wheelchair|电动轮椅|无障碍|accessibility
auto_rickshaw|三轮摩托车|三脚鸡,三蹦子,嘟嘟车,电动三轮车,自动人力车,黄包车|tuk
bicycle|自行车|单车,脚踏车,自行车骑士,飞驰,骑车,骑车疾驰|class cycle cycling cyclist gang ride spin spinning
kick_scooter|滑板车||
skateboard|滑板||board skate skater wheels
roller_skate|四轮滑冰鞋|旱冰,溜冰,溜冰鞋,轮式,运动|blades skates sport
bus_stop|公交车站|公交站,公共汽车站|
motorway|高速公路||highway road
railway_track|铁轨|火车,铁路|train
oil_drum|石油桶||
fuel_pump|油泵|加油,加油站,柴油,燃料,燃油|diesel gas gasoline station
wheel|车轮|圆圈,汽车,车辆,转动,轮胎|car circle tire turn vehicle
police_car_light|警车灯|紧急,警报,警灯,警示|alarm alert beacon emergency revolving siren
horizontal_traffic_light|横向的红绿灯|交通灯,信号灯|intersection signal stop stoplight
vertical_traffic_light|纵向的红绿灯|交叉口,交通灯,信号灯,直的红绿灯|drove intersection signal stop stoplight
stop_sign|停止标志|八角形,八边形|octagonal
construction|路障|施工|barrier
anchor|锚|停泊,工具,船|ship tool
ring_buoy|救生圈|安全,救援,救生用具,游泳,漂浮|float life lifesaver preserver rescue safety save saver swim
sailboat|帆船|游艇|boat resort sailing sea yacht
canoe|独木舟|船|boat
speedboat|快艇|亿万富翁,船,豪华游艇|billionaire boat lake luxury millionaire summer travel
passenger_ship|客轮|客船,旅客|
ferry|渡轮|旅客,渡船,轮船|boat passenger
motor_boat|摩托艇|船|
ship|船|旅客,旅行|boat passenger travel
airplane|飞机|喷气机,旅行,飞行|aeroplane fly flying jet plane travel
small_airplane|小型飞机|小飞机|aeroplane plane
airplane_departure|航班起飞|值机,出境,报到,登机,离境,飞机|aeroplane check departures plane
airplane_arrival|航班降落|到达,着陆,飞机|aeroplane arrivals landing plane
parachute|降落伞|帆伞,悬挂滑翔,滑翔,滑翔伞,跳伞|hang glide parasail skydive
seat|座位|位子,椅子|chair
helicopter|直升机|旅行,直升飞机|copter roflcopter travel vehicle
suspension_railway|空轨|悬挂,悬挂式单轨,空中轨道列车|
mountain_cableway|缆车|空中,索道|cable gondola lift ski
aerial_tramway|索道|空中,缆车|cable car gondola ropeway
satellite|卫星|太空|space
rocket|火箭|发射,太空,旅行|launch rockets space travel
flying_saucer|飞碟|UFO,不明飞行物,外星人,外星球|aliens extra terrestrial ufo
bellhop_bell|服务铃|行李员,酒店|hotel
luggage|行李箱|包装,手提箱,旅行,滚轮提箱|bag packing roller suitcase travel
hourglass_done|沙漏|时间,计时,计时器|sand time timer
hourglass_not_done|沙正往下流的沙漏|等待,计时器|hours timer waiting yolo
watch|手表|时间|clock time
alarm_clock|闹钟|小时,时间|hours hrs late time waiting
stopwatch|秒表|码表,计时,计时器|clock time
timer_clock|定时器|时间,计时,计时器|
mantelpiece_clock|座钟|台钟,壁炉钟,时钟|time
twelve_o_clock|十二点|00,12,12:00,整点,时间,点钟,钟|12 00 time
twelve_thirty|十二点半|12,12:30,30,时钟|12 30 clock time
one_o_clock|一点|00,1,1:00,时间|00 time
one_thirty|一点半|1,1:30,30,时间,钟|30 clock time
two_o_clock|两点|00,2,2:00,时钟|00 time
two_thirty|两点半|2,2:30,30,时间,钟|30 clock time
three_o_clock|三点|00,3,3:00,时钟|00 time
three_thirty|三点半|3,3:30,30,时间,钟|30 clock time
four_o_clock|四点|00,4,4:00,时钟|00 time
four_thirty|四点半|30,4,4:30,时间,钟|30 clock time
five_o_clock|五点|00,5,5:00,时钟|00 time
five_thirty|五点半|30,5,5:30,时钟|30 clock time
six_o_clock|六点|00,6,6:00,时钟|00 time
six_thirty|六点半|30,6,6:30,时钟|30 clock
seven_o_clock|七点|00,7,7:00,时钟|00
seven_thirty|七点半|30,7,7:30,时钟|30 clock
eight_o_clock|八点|00,8,8:00,时间,钟|00 time
eight_thirty|八点半|30,8,8:30,时钟|30 clock time
nine_o_clock|九点|00,9,9:00,时钟|00 time
nine_thirty|九点半|30,9,9:30,时钟|30 clock time
ten_o_clock|十点|00,10,10:00,时钟|10 00
ten_thirty|十点半|10,10:30,30,时钟|10 30 clock time
eleven_o_clock|十一点|00,11,11:00,时钟|11 00 time
eleven_thirty|十一点半|11,11:30,30,时钟|11 30 clock time
new_moon|朔月|新月,月亮|dark space
waxing_crescent_moon|蛾眉月|三日月,娥眉月,弯月,月亮,盈月|dreams space
first_quarter_moon|上弦月|月亮|space
waxing_gibbous_moon|盈凸月|月亮|space
full_moon|满月|月亮,望月|space
waning_gibbous_moon|亏凸月|月亮,衰落|space
last_quarter_moon|下弦月|月亮|space
waning_crescent_moon|残月|亏眉月,弯月,月亮|space
crescent_moon|弯月|娥眉月,新月形,月亮,残月,蛾眉月|ramadan space
new_moon_face|微笑的朔月|新月,月亮|space
first_quarter_moon_face|微笑的上弦月|月亮,蛾眉月|space
last_quarter_moon_face|微笑的下弦月|月亮,残月|dreams
thermometer|温度计|天气,气温|weather
sun|太阳|光线,晴,晴天,阳光明媚,阳光普照|bright rays space weather
full_moon_face|微笑的月亮|望月,满月|bright
sun_with_face|微笑的太阳|温暖阳光,阳光明媚|beach bright day heat shine sunny sunshine weather
ringed_planet|有环行星|土星|saturn saturnine
star|星星|五角星,白色星星|astronomy medium stars white
glowing_star|闪亮的星星|发光,闪光|glittery glow night shining sparkle win
shooting_star|流星|夜晚,太空,星空,陨落之星|falling night space
milky_way|银河|太空,星空|space
cloud|云|天气,阴|weather
sun_behind_cloud|阴|乌云蔽日,多云|cloudy weather
cloud_with_lightning_and_rain|雷阵雨|暴风雨,雷暴|thunderstorm
sun_behind_small_cloud|晴偶有云|天气,太阳,少云,阴|weather
sun_behind_large_cloud|多云|太阳,泠,阴|weather
sun_behind_rain_cloud|晴转雨|下雨,云,天气,太阳,晴时多云偶阵雨|weather
cloud_with_rain|下雨|云,天气|weather
cloud_with_snow|下雪|云,天气|cold weather
cloud_with_lightning|打雷|云,天气,闪电|weather
tornado|龙卷风|云,天气,旋风|weather whirlwind
fog|雾|云,霾|cloud weather
wind_face|大风|狂风,风吹|blow cloud
cyclone|台风|天气,旋风,晕,气旋,飓风,龙卷风|dizzy hurricane twister typhoon weather
rainbow|彩虹|LGBT,双性恋,同志,跨性别|gay genderqueer glbt glbtq lesbian lgbt lgbtq lgbtqia nature pride queer rain trans transgender weather
closed_umbrella|收起的伞|下雨,雨,雨伞|clothing rain
umbrella|伞|雨|clothing rain
umbrella_with_rain_drops|雨伞|下雨,雨滴|clothing drop weather
umbrella_on_ground|阳伞|下雨,地上的阳伞,太阳|rain sun
high_voltage|高压|危险,有电,闪电|danger electric electricity lightning nature thunder thunderbolt
snowflake|雪花|冷,天气|cold snow weather
snowman|雪与雪人|泠|cold man
snowman_without_snow|雪人|下雪,泠|cold man
comet|彗星|太空|space
fire|火焰|烧,燃烧|af burn hot lit litaf tool
droplet|水滴|冷,天气,泪,眼泪|cold comic drop nature sad sweat tear water weather
ocean|浪花|波浪,海洋|nature surf surfer surfing
jack_o_lantern|南瓜灯|万圣节,庆祝,灯笼|celebration halloween pumpkin
christmas_tree|圣诞树|庆祝,装饰|celebration
fireworks|焰火|庆典,庆祝,炮竹,烟花,爆竹|boom celebration entertainment yolo
sparkler|烟花|庆祝,火花,烟火,焰火|boom celebration fireworks sparkle
firecracker|爆竹|光亮,火花,炸药,烟火,烟花,爆炸,鞭炮|dynamite explosive fire fireworks light pop popping spark
sparkles|闪亮|星星,火花,闪光,闪耀|magic sparkle star
balloon|气球|庆祝,生日,节日|birthday celebrate celebration
tada|拉炮彩带|兴奋,呱呱叫,庆祝,派对,派对礼宾花,生日|awesome birthday celebrate celebration excited hooray woohoo
confetti_ball|五彩纸屑球|庆祝,彩色纸屑,舞会|celebrate celebration party woohoo
tanabata_tree|七夕树|庆祝,日本,条幅|banner celebration japanese
pine_decoration|门松|庆祝,日本,松树,盆栽,竹|celebration japanese plant
japanese_dolls|日本人形|人偶,娃娃,庆祝,日本人偶,节日|celebration doll festival
carp_streamer|鲤鱼旗|庆祝,日本,男孩节,长旗|celebration
wind_chime|风铃|庆祝,铃铛|bell celebration
moon_viewing_ceremony|赏月|中秋,佳节,庆祝,月亮,祭月|celebration
red_envelope|红包|利事,利是,好运,礼物,红信封,运气,钱|good ngb lai luck money see
ribbon|蝴蝶结|丝带,庆祝,缎带|celebration
wrapped_gift|礼物|包装,圣诞,庆祝,惊喜,生日礼物,盒子,礼品|birthday bow box celebration christmas present surprise
reminder_ribbon|提示丝带|庆典,庆祝,暗示,飘带|celebration
admission_tickets|入场券|票,门票|ticket
ticket|票|入场券,电影票|admission stub
military_medal|军功章|军队,勋章,奖章|award celebration
trophy|奖杯|冠军,奖励,奖品,奖赏,胜利,获胜|champion champs prize slay sport victory win winning
sports_medal|奖牌|获胜,运动会奖牌,运动员,金牌|award gold winner
1st_place_medal|金牌|奖牌,第一,第一名奖牌|first gold
2nd_place_medal|银牌|亚军,奖牌,第二,第二名奖牌|second silver
3rd_place_medal|铜牌|奖牌,季军,第三,第三名奖牌|bronze third
soccer_ball|足球|大罗,梅西,球赛,罗纳尔多,胖罗,英式足球,运动|football futbol sport
baseball|棒球|运动|ball sport
softball|垒球|手套,腋下,运动|ball glove sports underarm
basketball|篮球|打球,篮筐,运动|ball hoop sport
volleyball|排球|球赛|ball game
american_football|美式橄榄球||ball bowl sport super
rugby_football|英式橄榄球|运动|ball sport
tennis|网球|球拍|ball racquet sport
flying_disc|飞盘|圆盘,极限,极限运动,终极|ultimate
bowling|保龄球|全倒,运动|ball game sport strike
cricket_game|板球|球拍|
field_hockey|曲棍球|球棍,球赛|ball game stick
ice_hockey|冰球|球棍|game puck stick
lacrosse|袋棍球|得分,球棍,球门,运动,长曲棍球|ball goal sports stick
ping_pong|乒乓球|桌球,比赛,球拍|ball bat game paddle pingpong
badminton|羽毛球|球拍,羽球|birdie game racquet shuttlecock
boxing_glove|拳击手套||
martial_arts_uniform|练武服|制服,柔道,武术,空手道,跆拳道|judo karate taekwondo
goal_net|球门|球网|
in_hole|高尔夫球洞|果岭,果岭旗,高球|flag sport
ice_skate|滑冰|冰刀,溜冰|skating
fishing_pole|钓鱼竿|钓竿,鱼杆|entertainment sport
diving_mask|潜水面罩|浮潜,深潜|scuba snorkeling
running_shirt|运动背心|上衣,跑步,运动服,饰带|athletics
skis|滑雪|运动|snow sport
sled|雪橇|下雪,平底雪橇|luge sledge sleigh snow toboggan
curling_stone|冰壶|冰上溜石,比赛,游戏,石壶|game rock
bullseye|正中靶心的飞镖|命中,标的,直接命中,要害|bull direct entertainment game hit target
yoyo|悠悠球|上下起落,溜溜球,犹豫不决,玩具|fluctuate toy
kite|风筝|翱翔,飞翔|fly soar
water_pistol|水枪|工具,左轮,手枪,武器|handgun revolver tool weapon
pool_8_ball|台球|8 球制桌球,8号球,游戏,霹雳八球|billiard eight game
crystal_ball|水晶球|命运,工具,梦幻,童话,财富,魔法|fairy fairytale fantasy fortune future magic tale tool
magic_wand|魔棒|女巫,巫师,魔术,魔术师,魔杖,魔法|magician witch wizard
video_game|游戏手柄|游戏控制器,电子游戏|controller entertainment
joystick|游戏操控杆|电子游戏|game video videogame
slot_machine|老虎机|吃角子老虎,游戏,角子机,赌博,赌场|casino gamble gambling game slots
game_die|骰子|色子,骰子游戏|dice entertainment
puzzle_piece|拼图|图片,智力游戏,相扣,线索,联锁,部件|clue interlocking
teddy_bear|泰迪熊|填充,毛绒玩具,玩偶,玩具,玩物,长毛绒|plaything plush stuffed toy
piñata|彩罐|五月节,庆祝,皮纳塔,糖果,聚会,节日,墨西哥|candy celebrate celebration cinco de festive mayo party pinada
mirror_ball|镜球|派对,聚会,舞会,舞厅,舞蹈,蹦迪,迪斯科,闪耀|dance disco glitter party
nesting_dolls|套娃|俄罗斯套娃,俄罗斯娃娃,娃娃|babooshka baboushka babushka doll matryoshka russia
spade_suit|黑桃|扑克,牌,葵扇,黑桃花色|card game
heart_suit|红桃|扑克,牌,红心,红桃花色|card emotion game
diamond_suit|方片|扑克,方块,牌,牌局|card game
club_suit|梅花|扑克,梅花花色,牌,草花|card game
chess_pawn|兵|受骗者,国际象棋,牺牲品|dupe expendable
joker|大小王|大王,小丑,扑克,扑克小丑,牌,百搭牌,鬼牌|card game wildcard
mahjong_red_dragon|红中|方城之战,牌局,麻将,麻将红中|game
flower_playing_cards|花札|卡牌,日本,游戏,花斗,花牌|card game japanese
performing_arts|表演艺术|剧院,女演员,戏剧,演员,莎士比亚,面具|actor actress art entertainment mask theater theatre thespian
framed_picture|带框的画|加框的照片,博物馆,照片,画框,艺术|art museum painting
artist_palette|调色盘|创意,博物馆,多种色彩,娱乐,画家,画画,绘画,艺术,调色板|artsy arty colorful creative entertainment museum painter painting
thread|线|卷盘,绳子,缝纫,针|needle sewing spool string
sewing_needle|缝合针|线,绣花针,缝纫,缝线,缝衣针,裁剪|embroidery sew stitches sutures tailoring thread
yarn|毛线|线球,编织,钩针编织|ball crochet knit
knot|结|八字结,绳子,绳扣,麻线|cord rope tangled tie twine twist
glasses|眼镜|服饰,眼睛|clothing eye eyewear
sunglasses|墨镜|太阳镜|eye eyewear glasses
goggles|护目镜|护眼,水肺,游泳,潜水,焊接|dive eye protection scuba swimming welding
lab_coat|白大褂|医生,外衣,实验,实验人员,实验室白大褂,实验服,白衣,科学家,衣服|clothes doctor dr experiment jacket scientist white
safety_vest|救生衣|安全,紧急,背心,逃生|emergency
necktie|领带|工作,正式,衬衫领带|clothing employed serious shirt tie
t_shirt|T恤|休闲服装,恤衫|blue casual clothes clothing collar dressed shopping weekend
jeans|牛仔裤|休闲,周末,蓝色,裤子|blue casual clothes clothing denim dressed pants shopping trousers weekend
scarf|围巾|冷,包紧,围脖,头巾|bundle cold neck up
gloves|手套||hand
coat|外套|冷,夹克,超冷|brr bundle cold jacket up
socks|袜子|短袜,长袜|stocking
dress|连衣裙|衣服,裙子|clothes clothing dressed fancy shopping
kimono|和服|日本,衣服|clothing comfortable
sari|纱丽|印度,披肩,莎丽,衣服,连衣裙|clothing dress
one_piece_swimsuit|连体泳衣|一片式,泳装,游泳,连身泳衣|bathing suit
briefs|三角裤|一片式,内裤,泳衣,泳装,短裤|bathing one piece suit swimsuit underwear
shorts|短裤|内裤,四角裤,泳衣,泳装,泳裤,裤子|bathing pants suit swimsuit underwear
bikini|比基尼|三点式,泳装,游泳|bathing beach clothing pool suit swim
woman_s_clothes|女装|女生衣服,女衬衫,衣服|blouse clothing collar dress dressed lady shirt shopping
folding_hand_fan|折扇|凉,凉快,啪嗒声,害羞,扇动,扇子,拍手,热,羞涩,腼腆,舞蹈,调情,跳舞,降温|clack clap cool cooling dance flirt flutter hot shy
purse|钱包|血拼,铜板|clothes clothing coin dress fancy handbag shopping
handbag|手提包|包包,挎包,血拼|bag clothes clothing dress lady purse shopping
clutch_bag|手袋|包,化妆包,手拿,手拿包|clothes clothing dress handbag purse
shopping_bags|购物袋|包,逛街|bag hotel
backpack|书包|上学|backpacking bag bookbag education rucksack
thong_sandal|夹趾凉鞋|人字拖,沙滩,沙滩凉鞋,草屡|beach flip flop sandals shoe thongs ri
man_s_shoe|男鞋|棕色,皮鞋|brown clothes clothing feet foot kick shoes shopping
running_shoe|跑鞋|运动鞋|clothes clothing fast kick shoes shopping sneaker tennis
hiking_boot|登山鞋|健行,徒步,户外,背包,远足野营,露营,靴子|backpacking brown camping outdoors shoe
flat_shoe|平底鞋|一脚蹬,便鞋,平底芭蕾舞鞋,芭蕾舞鞋|ballet comfy flats slip slipper
high_heeled_shoe|高跟鞋|女,时装|clothes clothing dress fashion heels shoes shopping stiletto woman
woman_s_sandal|女式凉鞋||clothing shoe
ballet_shoes|芭蕾舞鞋|舞蹈,足尖鞋,跳舞|dance
woman_s_boot|女靴|女式靴子,靴子|clothes clothing dress shoe shoes shopping
hair_pick|发夹|圆蓬,头发,夹子,小刷子,梳子,梳理,爆炸头,非洲头|afro comb groom
crown|皇冠|国王,权力的游戏,王冠,王后,皇家|clothing family king medieval queen royal royalty win
woman_s_hat|女帽|女式,帽子,花园派对|clothes clothing garden hats party
top_hat|礼帽|帽子,正式,高帽|clothes clothing fancy formal magic
graduation_cap|毕业帽|四方帽,学位,学者|celebration clothing education hat scholar
billed_cap|鸭舌帽|帽子,棒球帽|baseball bent dad hat
military_helmet|军用头盔|军事,军队,士兵,战争,战士,部队|army soldier war warrior
rescue_worker_s_helmet|白十字头盔|安全帽,救援人员头盔|aid hat
prayer_beads|念珠|宗教,珠子,祈祷,项链|clothing necklace religion
lipstick|唇膏|化妆,化妆品,口红,约会|cosmetics date makeup
ring|戒指|结婚,订婚,钻戒,闪|diamond engaged engagement married romance shiny sparkling wedding
gem_stone|宝石|婚礼,珠宝,订婚,钻石|diamond engagement jewel money romance wedding
muted_speaker|已静音的扬声器|声音,安静,扬声器关闭,无声|quiet silent sound
speaker_low_volume|低音量的扬声器|低音量扬扬声,喇叭,小声,小音量,轻声|soft sound
speaker_medium_volume|中等音量的扬声器|中音量,中音量扬声器|
speaker_high_volume|高音量的扬声器|大声,大音量|music
loudspeaker|喇叭|公共广播,大声,广播,扩音器,通知|address communication loud public sound
megaphone|扩音器|呼喊,喇叭,喇叭筒,大声,通知|cheering sound
postal_horn|邮号|号角,喇叭,邮政|post
bell|铃铛|叮当,响铃,钟,钟声,铃声|break church sound
bell_with_slash|禁止响铃|响铃关闭,安静,无声,静音|forbidden mute not prohibited quiet silent sound
musical_score|乐谱|五线谱,曲谱,音乐,音符|music note
musical_note|音符|乐谱,五线谱,八分音符,音乐|music sound
musical_notes|多个音符|乐谱,五线谱,八分音符,音乐|music note sound
studio_microphone|录音室麦克风|音乐|mic music
level_slider|电平滑块|调节,调节滑块,音乐,音量|music
control_knobs|控制旋钮|调节,音乐|music
microphone|麦克风|k歌,卡拉ok,卡拉OK,唱K,唱歌|karaoke mic music sing sound
headphone|耳机|头戴式耳机,耳塞|earbud sound
radio|收音机|娱乐,广播,广播电台,无线电,电台|entertainment tbt video
saxophone|萨克斯管|乐器,吹奏,演奏,萨克斯风,音乐|instrument music sax
trumpet|小号|乐器,吹奏,喇叭,音乐|instrument music
accordion|手风琴|乐器,六角形风琴,音乐|box concertina instrument music squeeze squeezebox
guitar|吉他|乐器,弹奏,演奏,音乐|instrument music strat
musical_keyboard|音乐键盘|乐器,弹奏,演奏,钢琴|instrument music piano
violin|小提琴|乐器,是特拉迪瓦尔,演奏,音乐|instrument music
banjo|班卓琴|弦乐器,弹奏,音乐|music stringed
drum|鼓|音乐|drumsticks music
long_drum|长鼓|乐器,康加鼓,康茄鼓,敲,节奏,非洲手鼓|beat conga instrument rhythm
maracas|沙球|乐器,恰恰,打击乐器,拨浪鼓,摇,摇动,沙槌,沙铃,派对,舞蹈,音乐|cha dance instrument music party percussion rattle shake shaker
flute|长笛|乐器,乐队,木管乐器,横笛,短笛,竖笛,管乐器,菲菲笛,音乐|band fife flautist instrument marching music orchestra piccolo pipe recorder woodwind
harp|竖琴|丘比特,乐器,爱,管弦乐队,音乐|cupid instrument love music orchestra
mobile_phone|手机|手提电话,智能手机,电话,移动,移动电话,移动通信,通信|cell communication telephone
mobile_phone_with_arrow|带有箭头的手机|接收,智能手机,来电,电话,移动电话,通信|build call cell communication receive telephone
telephone|电话|固定电话,固话,座机|
telephone_receiver|电话听筒|固定电话,固话,座机,通信|communication phone voip
pager|寻呼机|BB 机,传呼机,通信|communication
fax_machine|传真机|传真号,发传真|communication
battery|电池|正极,电极,电源,负极|
low_battery|电池电量不足|低能量,电子,电池电量低|drained electronic energy power
electric_plug|电源插头|电插头,电线|electricity
laptop|笔记本电脑|PC,个人电脑,手提电脑|office pc personal
desktop_computer|台式电脑|PC,个人电脑,显示器,显示屏,计算机|monitor
printer|打印机|印刷机,喷墨打印,复印,扫描,激光打印|computer
keyboard|键盘|打字,按键,电脑,输入|computer
computer_mouse|电脑鼠标|有线鼠标,激光鼠标,点击,点按|
trackball|轨迹球|有线鼠标,电脑,追踪球,鼠标|computer
computer_disk|电脑光盘|MD,minidisk,mini光盘,迷你光盘,迷你光碟,迷你唱片|minidisk optical
floppy_disk|软盘|3.5英寸,便携,存储,电脑,磁盘|computer
optical_disk|光盘|cd,专辑,存储,影片,蓝光,音乐|blu ray computer dvd
dvd|DVD|dvd,光盘,光碟,影片,电脑,蓝光,音乐|blu ray cd computer disk optical
abacus|算盘|计算,计算器|calculation calculator
movie_camera|电影摄影机|录像,摄像机,摄录机|bollywood cinema film hollywood record
film_frames|影片帧|电影,电影胶卷,电影胶片,胶卷,胶片|cinema movie
film_projector|电影放映机|影片,投影仪,视频|cinema movie video
clapper_board|场记板|打板,拍电影|action movie
television|电视机|看电视,视频,节目|video
camera|相机|卡片相机,拍照,摄影,照片,自拍|photo selfie snap tbt trip video
camera_with_flash|开闪光灯的相机|带闪光灯的相机,拍照,闪光灯打开|video
video_camera|摄像机|录像,录像机,录影,拍摄,摄影机,视频|camcorder tbt
videocassette|录像带|VHS,录影带,磁带|old school tape vcr video
magnifying_glass_tilted_left|左斜的放大镜|工具,搜索,查找|lab pointing science search tool
magnifying_glass_tilted_right|右斜的放大镜|工具,搜索,查找|contact lab pointing science search tool
candle|蜡烛|光,烛光,烛火,照明,燃烧|light
light_bulb|灯泡|主意,想法,点子,电,白炽灯|comic electric idea
flashlight|手电筒|光,工具,照明|electric light tool torch
red_paper_lantern|红灯笼|光,喜庆,居酒屋,日本,节日,酒馆,餐馆|bar light restaurant
diya_lamp|印度油灯|排灯节,迪亚|light oil
notebook_with_decorative_cover|精装笔记本|书,写作,学校,封面,教育|book decorated education school writing
closed_book|合上的书本|书本合起|education
open_book|打开的书本|图书馆,小说,开卷,知识,读书,阅读|education fantasy knowledge library novels reading
green_book|绿色书本|图书馆,教育,绿皮书,阅读|education fantasy library reading
blue_book|蓝色书本|图书馆,教育,篮,蓝皮书,阅读|education fantasy library reading
orange_book|橙色书本|图书馆,教育,橘皮书,橘色,阅读|education fantasy library reading
books|书|图书馆,学习,学校,小说,教育,知识,阅读|book education fantasy knowledge library novels reading school study
notebook|笔记本|日记本,本子,记事本,记录|
ledger|账本|笔记本,记事本,记账,账簿|notebook
page_with_curl|带卷边的页面|卷曲,文书,文件,文档,纸张|document paper
scroll|卷轴|卷纸,画卷,纸,纸卷,羊皮纸|paper
page_facing_up|文件|文书,文档,页面向上|document paper
newspaper|报纸|传播,报道,新闻,看报,读报|communication news paper
rolled_up_newspaper|报纸卷|卷起,卷起的报纸,新闻|news paper
bookmark_tabs|标签页|书签,书签页标签,有书签的页面|mark marker
bookmark|书签|标签,读书,阅读|mark
label|标签|吊牌,标记,行李牌|tag
coin|硬币|富有,欧元,美元,财富,金,金属,金币,钱,银|dollar euro gold metal money rich silver treasure
money_bag|钱袋|付钱,十亿,变现,守财奴,富有,有钱,现金,百万,美元,赌钱,赢钱,钱包,银行|bank bet billion cash cost dollar gold million paid paying pot rich win
yen_banknote|日元|日币,现金,纸币,货币,钞票,钱,银行|bank bill currency money note
dollar_banknote|美元|现金,纸币,美刀,美钞,货币,钱,银行|bank bill currency money note
euro_banknote|欧元|现金,纸币,货币,钞票,钱,银行|100 bank bill currency money note rich
pound_banknote|英镑|现金,纸币,货币,钞票,钱,银行|bank bill billion cash currency money note pounds
money_with_wings|长翅膀的钱|纸币,花钱,飞|bank banknote bill billion cash dollar fly million note pay
credit_card|信用卡|借记卡,刷卡,收钱,现金,现金卡,贷记卡,银行,银行卡|bank cash charge money pay
receipt|收据|会计,信封,凭据,发票,收条,簿记,记账,证据,证明,账单|accounting bookkeeping evidence invoice proof
chart_increasing_with_yen|趋势向上且带有日元符号的图表|上扬,上涨,日元升值,日元汇率,日币,货币,货币升值图表,走势|bank currency graph growth market money rise trend upward
envelope|信封|信件,信息,来信,电子邮件,电邮,邮件|mail email letter
e_mail|电子邮件|信件,信封,电邮|letter
incoming_envelope|来信|信件,信封,发送,接收,收信,收到来信,收到邮件,电子邮件,电邮,邮件|delivering mail email letter receive sent
envelope_with_arrow|收邮件|信件,信封,发信,发出,发送,发邮件,有箭头的信封|communication down mail email letter outgoing send sent
outbox_tray|发件箱|信件,发信,发送,发邮件,收件箱,电子邮件,电邮,邮件|box email letter mail sent
inbox_tray|收件箱|信件,接收,收信,收到邮件,电子邮件,电邮,邮件|box email letter mail receive zero
package|包裹|快递,指向,盒子,箱子,装货,运送|box communication delivery parcel shipping
closed_mailbox_with_raised_flag|有待收信件|信箱,旗标,有新信件,邮箱,邮箱关闭红旗升起|communication mail postbox
closed_mailbox_with_lowered_flag|无待收信件|信箱,信箱关闭红旗放下,放下,旗标,无新信件|mail postbox
open_mailbox_with_raised_flag|有新信件|信箱,信箱打开红旗升起,打开,旗标,有待收信件|postbox
open_mailbox_with_lowered_flag|无新信件|信箱,信箱打开,信箱打开红旗放下,旗标,无待收信件,邮件,邮递|postbox
postbox|邮筒|信,信箱,寄信,邮箱|mail mailbox
ballot_box_with_ballot|投票箱|盒子,选举,选票|
pencil|铅笔|橡皮,橡皮擦,画画,画笔,绘画|
black_nib|钢笔尖|写字,硬笔,黑色笔尖|pen
fountain_pen|钢笔|写字,硬笔|
pen|笔|原子笔,圆珠笔|
paintbrush|画笔|刷,毛笔,画刷,笔刷|painting
crayon|蜡笔|油画棒,画棒|
memo|备忘录|便条,便条簿,便笺,铅笔|communication media notes pencil
briefcase|公文包|上班,公事包,办公室,手提包,文件|office
file_folder|文件夹|办公,文具,硬纸夹|
open_file_folder|打开的文件夹|办公,打开文件夹,文具|
card_index_dividers|索引分隔文件夹|分隔卡,隔板|
date|日历|日期|
tear_off_calendar|手撕日历|日期|
spiral_notepad|线圈本|文具,笔记本,记事本|
spiral_calendar|线圈日历|日期,记事本|
card_index|卡片索引|卡牌索引,名片索引,目录|old rolodex school
chart_increasing|趋势向上的图表|上升,上涨,上涨图表,上涨趋势线,成长,趋势线|data graph growth right up upward
chart_decreasing|趋势向下的图表|下跌,下跌图表,下跌趋势线,下降,趋势线|data down downward graph negative
bar_chart|条形图|图形,图表,柱形图,直方图,资料,长条图|data graph
clipboard|剪贴板|写字夹板,写字板,剪贴簿,夹子,待办事项,待办表,纸张|do list notes
pushpin|图钉|固定,拼贴,按钉|collage pin
round_pushpin|圆图钉|位置,固定|location map pin
paperclip|回形针|万字夹,回纹针,曲别针,纸夹|
linked_paperclips|连起来的两个回形针|万字夹,回纹针,曲别针,纸夹,连接,连接的回形针|link paperclip
straight_ruler|直尺|尺子,数学,文具,测量,量,长度|angle edge math straightedge
triangular_ruler|三角尺|数学,文具,测量,角度|angle math rule set slide triangle
scissors|剪刀|修剪,剪子,剪裁,工具|cut cutting paper tool
card_file_box|卡片盒|存档,文件,标签,档案,箱,索引|
file_cabinet|文件柜|存档,归档,收纳,档案|filing paper
wastebasket|垃圾桶|垃圾篓,废纸篓|can garbage trash waste
locked|合上的锁|上锁,私密,锁住,锁头,锁定|closed private
unlocked|打开的锁|取消锁定,开锁,破解,解锁|cracked lock open
locked_with_pen|墨水笔和锁|笔尖,钢笔,隐私|nib privacy
locked_with_key|钥匙和锁|安全,脚踏车锁,锁上|bike secure
key|钥匙|密码,密钥,开锁,解锁,锁|keys lock major password unlock
old_key|老式钥匙|古老的钥匙,旧钥匙,线索|clue lock
hammer|锤子|修理,家居修缮,工具,敲,施工,砸,铁锤|home improvement repairs tool
axe|斧头|切,劈,木头,砍|ax chop hatchet split wood
pick|铁镐|工具,挖,挖掘,采矿,锄头,鹤嘴锄|hammer mining tool
hammer_and_pick|锤子与镐|工具,铁锤,铁镐,镐子|tool
hammer_and_wrench|锤子与扳手|工具,铁锤|spanner tool
dagger|匕首|剑,武器,短刀,短剑|weapon
crossed_swords|交叉放置的剑|十字,双剑,战死,武器|weapon
bomb|炸弹|爆炸|boom comic dangerous explosion hot
boomerang|回旋镖|反弹,回弹,土著,武器,飞镖|rebound repercussion weapon
bow_and_arrow|弓和箭|人马座,射手,射手座,射箭,弓箭|archer sagittarius tool weapon zodiac
shield|盾牌|武器,防御|weapon
carpentry_saw|木工锯|修剪,工具,木匠,木材,锯子|carpenter cut lumber tool trim
wrench|扳手|家居修缮,工具,螺丝扳手|home improvement spanner tool
screwdriver|螺丝刀|工具|flathead handy screw tool
nut_and_bolt|螺母与螺栓|工具,螺丝,螺帽,螺钉|home improvement tool
gear|齿轮|传动,工具,机械,零件|cog cogwheel tool
clamp|夹钳|压缩,夹具,工具,机械,紧固|compress tool vice
balance_scale|天平|公平,公正,天秤,天秤座,星座,正义,法律|justice libra tool weight zodiac
white_cane|盲杖|拐杖,无障碍,盲人|accessibility blind
link|链接|网址,链条,锁链|links
broken_chain|断链|手铐,断开,断开的链条,自由,链条|break breaking cuffs freedom
chains|链条|铁链,锁链|chain
hook|挂钩|卖点,弯钩,抓,曲线,钩子,钩状物,鱼钩|catch crook curve ensnare point selling
toolbox|工具箱|大箱子,机修,箱子,红盒子|box chest mechanic red tool
magnet|磁铁|U 型,吸引,吸引力,正负,磁性,马蹄铁|attraction horseshoe magnetic negative positive shape
ladder|梯子|台阶,梯级,横档,爬,爬梯,阶梯|climb rung step
shovel|铲|埋,挖,掘,洞,种植,花园,锹,雪|bury dig garden hole plant scoop snow spade
alembic|蒸馏器|净化,化学,实验,工具|chemistry tool
test_tube|试管|化学,化学家,实验,实验室,科学|chemist chemistry experiment lab science
petri_dish|培养皿|实验室,生物学,生物学家,细菌|bacteria biologist biology culture lab
dna|DNA|基因,演化,生命,生物学家,进化,遗传学|biologist evolution gene genetics life
microscope|显微镜|实验,实验室,工具,生物,科学,细胞|experiment lab science tool
telescope|望远镜|外星人,天体,天文,天文学,工具,接触,科学,观星|contact extraterrestrial science tool
satellite_antenna|卫星天线|信号接收,卫星接收天线,卫星碟形天线,外星人,接触|aliens contact dish science
syringe|注射器|医学,医生,工具,打针,接种,治疗,疫苗,药,针头,针筒|doctor flu medicine needle shot sick tool vaccination
drop_of_blood|血滴|医疗,月经,流血,献血,经血,输血|bleed donation injury medicine menstruation
pill|药丸|医生,吃药,治疗,生病,用药,维他命,药物|doctor drugs medicated medicine pills sick vitamin
adhesive_bandage|创可贴|OK绷,伤口,受伤,绷带,胶布|
crutch|拐杖|受伤,手杖,残疾,活动助行类辅具,辅助|aid cane disability help hurt injured mobility stick
stethoscope|听诊器|医生,医疗,心脏,心跳,诊断|doctor heart medicine
x_ray|X射线|X 射线,医生,医疗,骨架,骨骼|bones doctor medical skeleton skull
door|门|出入口,房间|back closet front
elevator|电梯|升降机,可达性|accessibility hoist lift
mirror|镜子|化妆,反射,反射镜,窥镜|makeup reflection reflector speculum
window|窗户|开窗,新鲜空气,景色,窗口,窗框,透明|air frame fresh opening transparent view
bed|床|宾馆,睡,睡眠,睡觉|hotel sleep
couch_and_lamp|沙发和灯|家,阅读|hotel
chair|椅子|坐,坐下,座位,椅背|seat sit
toilet|马桶|WC,卫生间,厕所,洗手间|bathroom
plunger|活塞|便便,吸力,搋子,水管工,通厕所,马桶|cup force plumber poop suction toilet
shower|淋浴|喷头,喷水,水,洗澡 花洒,花洒|water
bathtub|浴缸|沐浴,泡沫浴,泡澡,洗澡,浴盆,澡盆|bath
mouse_trap|捕鼠器|奶酪,老鼠夹,诱饵,陷进,陷阱|bait cheese lure mousetrap snare
razor|剃须刀|刮,刮刀,剃刀,毛,胡子,锋利|sharp shave
lotion_bottle|乳液瓶|保湿乳液,护肤霜,洗剂瓶,洗发水,洗发露,防嗮霜,防晒霜|moisturizer shampoo sunscreen
safety_pin|安全别针|扣针|diaper punk rock
broom|扫帚|女巫,巫婆,打扫,扫地,清洁|cleaning sweeping witch
basket|筐|农作,洗衣,种植,篮子,脏衣篮,野餐|farming laundry picnic
roll_of_paper|卷纸|卫生纸,手纸,纸卷,纸巾|towels
bucket|桶|缸|cask pail vat
soap|皂|杀菌,泡沫,洗手,洗澡,清洁,肥皂泡,肥皂盒,肥皂盘|bar bathing clean cleaning lather soapdish
bubbles|气泡|打嗝,水下,泡泡,清洁,漂浮,珍珠状,肥皂,肥皂泡|bubble burp clean floating pearl soap underwater
toothbrush|牙刷|刷子,卫生,情节,洗漱,浴室,清洁,牙科,牙齿|bathroom brush clean dental hygiene teeth toiletry
sponge|海绵|吸收,吸水,多孔,浸泡,清洁,渗透|absorbing cleaning porous soak
fire_extinguisher|灭火器|压制,火灾,熄灭|extinguish quench
shopping_cart|购物车|手推车,采购|trolley
cigarette|香烟|卷烟,吸烟,抽烟,烟草|
coffin|棺材|埋葬,死亡,灵柩,葬礼,陵墓|dead death vampire
headstone|墓碑|公墓,坟墓,墓园,墓地,安息,死亡,纪念|cemetery dead grave graveyard memorial rip tomb tombstone
funeral_urn|骨灰缸|丧礼,死亡,瓮,葬礼,骨灰罐|ashes death
nazar_amulet|纳扎尔护身符|小装饰品,恶魔之眼,珠子,符咒,蓝色,邪眼|bead blue charm evil eye talisman
hamsa|法蒂玛之手|保护,好运,手掌,护身符,玛丽,米里亚姆|amulet fatima fortune guide hand mary miriam palm protect protection
moai|摩埃|复活岛,复活节岛,复活节岛石像,摩艾,摩艾石像,旅行,毛埃|statue stoneface travel
placard|标语牌|告示,布告,标牌,海报,示威,纠察队标语牌,警戒哨|card demonstration notice picket plaque protest sign
identification_card|身份证|ID,凭证,安全,执照,证件|credentials document id license security
atm_sign|取款机|ATM,提款机,柜员机,标识,银行|automated bank cash money teller
litter_in_bin_sign|倒垃圾|垃圾丢弃处,垃圾入篓,垃圾桶|litterbin
potable_water|饮用水|可以喝的,喝水,接水,水龙头|drinking
wheelchair_symbol|轮椅标识|无障碍,残疾,残障,轮椅符号|access handicap
men_s_room|男厕|卫生间,厕所,洗手间,男士|bathroom lavatory man restroom toilet wc
women_s_room|女厕|卫生间,厕所,女士,洗手间|bathroom lavatory restroom toilet wc woman
restroom|卫生间|WC,厕所,洗手间|bathroom lavatory toilet wc
baby_symbol|宝宝|婴儿,换尿片,母婴室|changing
water_closet|厕所|卫生间,洗手间,盥洗室|bathroom lavatory restroom toilet
passport_control|护照检查|安检,通行证|
customs|海关|行李打包|packing
baggage_claim|提取行李|旅行|arrived bags case checked journey packing plane ready travel trip
left_luggage|寄存行李|储物柜|baggage case locker
warning|警告|小心|caution
children_crossing|儿童过街|交通,安全,指示牌,行人|child pedestrian traffic
no_entry|禁止通行|交通,禁止入内,禁行,请勿入内,请勿驶入|do fail forbidden not pass prohibited traffic
prohibited|禁止|不准,不许,严禁,禁入,禁行,阻止|forbidden not smoke
no_bicycles|禁止自行车|严禁,交通,禁行自行车,非机动车|bicycle bike forbidden not prohibited
no_smoking|禁止吸烟|严禁,抽烟,禁烟|forbidden not prohibited smoke
no_littering|禁止乱扔垃圾|严禁,禁丢垃圾|forbidden prohibited
non_potable_water|非饮用水|禁止用水,节约用水,非直饮水|dry drinking prohibited
no_pedestrians|禁止行人通行|严禁|forbidden not pedestrian prohibited
no_mobile_phones|禁止使用手机|严禁,电话|cell forbidden not phone prohibited telephone
no_one_under_eighteen|18禁|儿童不宜,未成年人不宜,禁止|18 age forbidden not prohibited restriction
radioactive|辐射|放射性,标识|
biohazard|生物危害|动物,当心感染,污染,警告|
up_arrow|向上箭头|北,方位,方向,标识|cardinal direction north
up_right_arrow|右上箭头|东北,方位,方向,标识|direction intercardinal northeast
right_arrow|向右箭头|东,方向,标识|cardinal direction east
down_right_arrow|右下箭头|东南,方位,方向,标识|direction intercardinal southeast
down_arrow|向下箭头|南,基本,方位,正南|cardinal direction south
down_left_arrow|左下箭头|方向,标识,西南|direction intercardinal southwest
left_arrow|向左箭头|方向,标识,西|cardinal direction west
up_left_arrow|左上箭头|方向,标识,西北|direction intercardinal northwest
up_down_arrow|上下箭头||
left_right_arrow|左右箭头||
right_arrow_curving_left|右转弯箭头|向左弯曲的右箭头|
left_arrow_curving_right|左转弯箭头|向右弯曲的左箭头|
right_arrow_curving_up|右上弯箭头|向上弯曲的右箭头|
right_arrow_curving_down|右下弯箭头|向下弯曲的右箭头|
clockwise_vertical_arrows|顺时针垂直箭头|刷新,垂直顺时针箭头,方向,标识,重新载入,顺时针箭头|arrow refresh reload
counterclockwise_arrows_button|逆时针箭头按钮|倒转,再次,刷新|again anticlockwise arrow deja refresh rewindershins vu
back_arrow|返回箭头|回退|
end_arrow|结束箭头|终点|
on_arrow|ON! 箭头|开始,标识|mark
soon_arrow|SOON 箭头|在路上,立刻回来,马上|brb omw
top_arrow|置顶|向上,标识|homie up
place_of_worship|宗教场所|地点,崇拜,敬神,礼拜,祈祷|pray religion
atom_symbol|原子符号|无神论,物质|atheist
om|奥姆|印度,印度教,唵,宗教|hindu religion
star_of_david|六芒星|六角星,大卫之星,大卫星,宗教,犹太,犹太教|jew jewish judaism religion
wheel_of_dharma|法轮|佛,宗教,舵,轮盘,达摩|buddhist religion
yin_yang|阴阳|太极,宗教,道,道教|difficult lives religion tao taoist total yinyang
latin_cross|十字架|基督,天主教,宗教|christ christian religion
orthodox_cross|东正教十字架|基督,宗教,正教会十字|christian religion
star_and_crescent|星月|伊斯兰,宗教,斋戒月,穆斯林|islam muslim ramadan religion
peace_symbol|和平符号||healing peaceful
menorah|烛台|光明节,宗教,灯台,犹太,犹太教|candelabrum candlestick hanukkah jewish judaism religion
dotted_six_pointed_star|带中间点的六芒星|六芒星加圆点,六角星,命运,犹太,犹太教|fortune jewish judaism
khanda|坎达|信仰,卡尔萨,善业与佩剑得胜,坎达长剑,宗教,锡克,锡克教,锡克教徒|deg fateh khalsa religion sikh sikhism tegh
aries|白羊座|公羊,星座,牡羊座|horoscope ram zodiac
taurus|金牛座|公牛,星座|bull horoscope ox zodiac
gemini|双子座|孪生子,星座|horoscope twins zodiac
cancer|巨蟹座|星座,螃蟹|crab horoscope zodiac
leo|狮子座|星座,雄狮|horoscope lion zodiac
virgo|处女座|室女座,星座,黄道十二宫|horoscope zodiac
libra|天秤座|平衡,星座,正义|balance horoscope justice scales zodiac
scorpio|天蝎座|星座,蝎子|horoscope scorpion zodiac
sagittarius|射手座|人马座,弓箭手,星座|archer horoscope zodiac
capricorn|摩羯座|天宫图,山羊,星座|goat horoscope zodiac
aquarius|水瓶座|星座|bearer horoscope water zodiac
pisces|双鱼座|星座|fish horoscope zodiac
ophiuchus|蛇夫座|星座|bearer serpent snake zodiac
shuffle_tracks_button|随机播放音轨按钮|交叉,打乱|arrow crossed
repeat_button|重复按钮|循环,循环播放,箭头,顺时针|arrow clockwise
repeat_single_button|重复一次按钮|单曲循环,循环,箭头,顺时针|arrow clockwise once
play_button|播放按钮|三角,右,向右,箭头|right triangle
fast_forward_button|快进按钮|双箭头,向前,快速|arrow double
next_track_button|下一个音轨按钮|三角,下一曲,下一首,往后,箭头|arrow scene triangle
play_or_pause_button|播放或暂停按钮|三角,向右|arrow right triangle
reverse_button|倒退按钮|三角,倒转,后退,向左,左|left triangle
fast_reverse_button|快退按钮|倒回,双箭头,快速倒带|arrow double
last_track_button|上一个音轨按钮|三角,上一曲,上一首,箭头|arrow scene triangle
upwards_button|向上三角形按钮|向上按钮,往上,箭头|red
fast_up_button|快速上升按钮|双箭头,向上,快速向上|
downwards_button|向下三角形按钮|向下按钮,往下,箭头|red
fast_down_button|快速下降按钮|双箭头,向下,快速向下|
pause_button|暂停按钮|停止,双条形|
stop_button|停止按钮|方形,正方形,终止|square
record_button|录制按钮|制作,圆,录像,录音|circle
eject_button|推出按钮|向上三角,弹出|
cinema|电影院|剧院,场所,影片,摄影机|camera film movie
dim_button|低亮度按钮|昏暗,暗|
bright_button|高亮度按钮|太阳,明亮|light
antenna_bars|信号强度条|天线,手机|bar cell communication mobile phone telephone
wireless|无线|Wi-Fi,WLAN,互联网,宽带,智能手机,热点,电脑,网络,计算机,连接|broadband computer connectivity hotspot internet network router smartphone wi fi wifi wlan
vibration_mode|振动模式|手机,震动|cell communication mobile phone telephone
mobile_phone_off|手机关机|关闭,关闭手机|cell telephone
female_sign|女性符号|雌性|woman
male_sign|男性符号|雄性|man
transgender_symbol|跨性别符号||
multiply|乘|x,取消|cancel sign
plus|加|十字,数学|
minus|减|数学,横线|math
divide|除|数学|math
heavy_equals_sign|粗等号|回答,平等,数学,相等,等于,答案|answer equal equality math
infinity|无穷大|宇宙,无尽,极大|forever unbounded universal
double_exclamation_mark|双感叹号|！,！！,两个,双叹号,吃惊,标点符号|punctuation
exclamation_question_mark|感叹疑问号|！,！？,？,叹号,叹号加问号,吃惊,标点符号,疑问惊叹号|punctuation
red_question_mark|红色问号|为什么,标点,标点符号,疑问|punctuation
white_question_mark|白色问号|？,为什么,标点符号,空心,空心问号,问题|outlined punctuation
white_exclamation_mark|白色感叹号|！,吃惊,标点符号,白色叹号,空心,空心叹号|outlined punctuation
red_exclamation_mark|红色感叹号|！,吃惊,惊讶,标点符号|punctuation
wavy_dash|波浪型破折号|标点符号,波浪线,浪花,象声号|punctuation
currency_exchange|货币兑换|外汇,换汇,汇率,流通,银行|bank money
heavy_dollar_sign|粗美元符号|现金,美刀,货币,金钱|billion cash charge currency million money pay
medical_symbol|医疗标志|医学,蛇杖,阿斯克勒庇俄斯,阿斯克勒庇俄斯蛇杖|aesculapius medicine staff
recycling_symbol|回收标志|再利用,再生,循环|
fleur_de_lis|百合花饰|鸢尾花|knights
trident_emblem|三叉戟徽章|工具,波塞冬,船,锚|anchor poseidon ship tool
name_badge|姓名牌|徽章,胸牌,证章|
japanese_symbol_for_beginner|日本新手驾驶标志|V 型臂章,V形图案,人字形图记,军警,叶状,实习,箭尾|chevron green leaf tool yellow
hollow_red_circle|红色空心圆圈|0,O形,大,大圆圈,零|heavy large
white_check_mark|勾号按钮|完成,打勾,绿色打勾|checked checkmark complete completed done fixed tick
check_box_with_check|勾选框|做好,勾号,复选框,带勾方格,打勾,搞定,选票|checked done off tick
check_mark|勾号|对勾,打勾,正确|checked checkmark done tick
cross_mark|叉号|x,乘,交叉,取消,相乘|cancel multiplication multiply
cross_mark_button|叉号按钮|乘,乘号,取消,方形|multiplication multiply square
curly_loop|卷曲环|单环,日本单环标志|curl
double_curly_loop|双卷曲环|免费电话,双环,日本免费电话标志|curl
part_alternation_mark|庵点|开始歌唱,歌记号|
eight_spoked_asterisk|八轮辐星号|八芒星|
eight_pointed_star|八角星||
sparkle|火花|烟火,闪光,闪耀|
copyright|版权||
registered|注册|注册标记|
trade_mark|商标|产品|trademark
splatter|泼溅|喷洒,污渍,油漆,溢出|drip holi ink liquid mess paint spill stain
hash|按键: #||
asterisk|按键: *||
zero|按键: 0||
one|按键: 1||
two|按键: 2||
three|按键: 3||
four|按键: 4||
five|按键: 5||
six|按键: 6||
seven|按键: 7||
eight|按键: 8||
nine|按键: 9||
ten|按键: 10||
input_latin_uppercase|输入大写拉丁字母|ABCD,大写字母,大写字母键,打字,拉丁文,输入法|letters
input_latin_lowercase|输入小写拉丁字母|abcd,小写字母,小写字母键,打字,拉丁文,输入小写字母,输入法|letters
1234|输入数字|1234,打字|
input_symbols|输入符号|字符,打字|
input_latin_letters|输入拉丁字母|abc,打字,拉丁字母键,拉丁文,输入字母|alphabet
a_button_blood_type|A型血|a,字母a,按钮,血型,血液|
ab_button_blood_type|AB型血|ab,字母ab,按钮,血型,血液|
b_button_blood_type|B型血|b,按钮,血型,血液|
cl_button|CL按钮|cl,手机,清理,清除|
cool_button|cool按钮|按键,酷|
free_button|免费按钮|free,不收费,自由|
information_source|信息|信息中心,查询,资料|
id_button|ID按钮|id,按键,识别,身份|identity
circled_m|圆圈包围的M|m,字母,米|circle
new_button|new按钮|按键,新,新的|
ng_button|NG按钮|ng,按键,花絮|
o_button_blood_type|O 型血|o,O型血,字母o,按钮,血型,血液|
ok_button|OK按钮|ok按钮,同意,按键|okay
p_button|停车按钮|p,按键,泊车|
sos_button|SOS按钮|sos,按键,救命,求救,求救钮|help
up_button|up按钮|向上,按键|mark
vs_button|VS按钮|vs,对,对决,按键|versus
japanese_here_button|日文的“这里”按钮|koko,按键,日语,此处,片假名|katakana
japanese_service_charge_button|日文的“服务费”按钮|sa,按键,收费,日文sa,日语,片假名|katakana
japanese_monthly_amount_button|日文的“月总量”按钮|按键,日本,月度,统计,表意文字|ideograph
japanese_not_free_of_charge_button|日文的“收费”按钮|按键,日本,有,有料,表意文字,要收费,费用|ideograph
japanese_reserved_button|日文的“预留”按钮|保留,指,按键,日本,表意文字,预定,预订|ideograph
japanese_bargain_button|日文的“议价”按钮|得,按键,日本,表意文字,讨价还价|
japanese_discount_button|日文的“打折”按钮|割,折扣,按键,日本,表意文字|ideograph
japanese_free_of_charge_button|日文的“免费”按钮|免钱,按键,无,日本,表意文字|ideograph
japanese_prohibited_button|日文的“禁止”按钮|严禁,按键,日本,表意文字|ideograph
japanese_acceptable_button|日文的“可接受”按钮|按键,日本,表意文字,许可|ideograph
japanese_application_button|日文的“申请”按钮|日本,日语,申请书,申请表,表意文字|ideograph
japanese_passing_grade_button|日文的“合格”按钮|及格,按键,日本,表意文字,过关,通过|ideograph
japanese_vacancy_button|日文的“有空位”按钮|日本,日语,空闲,表意文字|ideograph
japanese_congratulations_button|日文的“祝贺”按钮|庆贺,按键,日本,祝福,表意文字|ideograph
japanese_secret_button|日文的“秘密”按钮|保密,按键,日本,表意文字|ideograph
japanese_open_for_business_button|日文的“开始营业”按钮|开门,按键,日本,营业中,表意文字|ideograph
japanese_no_vacancy_button|日文的“没有空位”按钮|座位,按键,日本,满,表意文字|ideograph
red_circle|红色圆|几何,圈,红圈|geometric
orange_circle|橙色圆|圆圈,圈|
yellow_circle|黄色圆|圈|
green_circle|绿色圆|圆圈,圈|
blue_circle|蓝色圆|圈,蓝圈|geometric
purple_circle|紫色圆|圆圈,圈|
brown_circle|棕色圆|圆圈,圈|
black_circle|黑色圆|圈|geometric
white_circle|白色圆|圈,白圈|geometric
red_square|红色方块|方框,正方形|card penalty
orange_square|橙色方块|方框,正方形|
yellow_square|黄色方块|方框,正方形|card penalty
green_square|绿色方块|方框,正方形|
blue_square|蓝色方块|方框,正方形|
purple_square|紫色方块|方框,正方形|
brown_square|棕色方块|方框,正方形|
black_large_square|黑线大方框|方形,正方形,黑色,黑色大方形|geometric
white_large_square|白线大方框|方形,正方形,白色,白色方块|geometric
black_medium_square|黑色中方块|中等,几何,方形,正方形|geometric
white_medium_square|白色中方块|中等,方形,正方形|geometric
black_medium_small_square|黑色中小方块|方形,正方形|geometric
white_medium_small_square|白色中小方块|中小 正方形,几何,方形|geometric
black_small_square|黑色小方块|几何,几何图形,方形,正方形|geometric
white_small_square|白色小方块|方形,正方形|geometric
large_orange_diamond|橙色大菱形|方块,方片,橘色方块,橘黄色,橙色方块,钻石|geometric
large_blue_diamond|蓝色大菱形|方块,方片,钻石|geometric
small_orange_diamond|橙色小菱形|方块,方片,橘色方块,橘黄色|geometric
small_blue_diamond|蓝色小菱形|方片,蓝色方块,钻石|geometric
red_triangle_pointed_up|红色正三角|三角形,向上|geometric
red_triangle_pointed_down|红色倒三角|三角形,下,向下|geometric
diamond_with_a_dot|带圆点的菱形|中心,内部,方块,方块内有点,梅花形|comic geometric
radio_button|单选按钮|单独,单选钮,圆心,按键,选中|geometric
white_square_button|白色方形按钮|白线方形按钮,白线正方形按钮,白色正方形按钮,白边线方形按钮,白边线正方形按钮|geometric outlined
black_square_button|黑色方形按钮|几何,几何图形,黑线方形按钮,黑线正方形按钮,黑色正方形按钮,黑边线方形按钮,黑边线正方形按钮|geometric
chequered_flag|黑白方格旗|格子旗,竞赛,终点,终点旗|finish flags game race racing sport win
triangular_flag|三角旗|升旗,旗杆上的三角旗,旗杆上的旗帜,红色旗帜,高尔夫|construction golf
crossed_flags|交叉旗|对叉,旗帜,日本|celebration cross japanese
black_flag|黑旗|摇黑棋,黑色旗,黑色旗子,黑色旗帜|
white_flag|白旗|白色旗子,白色旗帜|
rainbow_flag|彩虹旗|双性,同性,多色,旗帜,跨性别|bisexual gay genderqueer glbt glbtq lesbian lgbt lgbtq lgbtqia pride queer trans transgender
transgender_flag|跨性别旗|旗帜,浅蓝色,白色,粉红色|blue light pink white
pirate_flag|海盗旗|掠夺,海上,财宝,骷髅|jolly plunder roger treasure
ascension_island|旗: 阿森松岛||flag
andorra|旗: 安道尔||flag
united_arab_emirates|旗: 阿拉伯联合酋长国||flag
afghanistan|旗: 阿富汗||flag
antigua_barbuda|旗: 安提瓜和巴布达||flag
anguilla|旗: 安圭拉||flag
albania|旗: 阿尔巴尼亚||flag
armenia|旗: 亚美尼亚||flag
angola|旗: 安哥拉||flag
antarctica|旗: 南极洲||flag
argentina|旗: 阿根廷||flag
american_samoa|旗: 美属萨摩亚||flag
austria|旗: 奥地利||flag
australia|旗: 澳大利亚||flag
aruba|旗: 阿鲁巴||flag
åland_islands|旗: 奥兰群岛||flag
azerbaijan|旗: 阿塞拜疆||flag
bosnia_herzegovina|旗: 波斯尼亚和黑塞哥维那||flag
barbados|旗: 巴巴多斯||flag
bangladesh|旗: 孟加拉国||flag
belgium|旗: 比利时||flag
burkina_faso|旗: 布基纳法索||flag
bulgaria|旗: 保加利亚||flag
bahrain|旗: 巴林||flag
burundi|旗: 布隆迪||flag
benin|旗: 贝宁||flag
st_barthelemy|旗: 圣巴泰勒米||flag barth lemy
bermuda|旗: 百慕大||flag
brunei|旗: 文莱||flag
bolivia|旗: 玻利维亚||flag
caribbean_netherlands|旗: 荷属加勒比区||flag
brazil|旗: 巴西||flag
bahamas|旗: 巴哈马||flag
bhutan|旗: 不丹||flag
bouvet_island|旗: 布韦岛||flag
botswana|旗: 博茨瓦纳||flag
belarus|旗: 白俄罗斯||flag
belize|旗: 伯利兹||flag
canada|旗: 加拿大||flag
cocos_keeling_islands|旗: 科科斯（基林）群岛||flag
congo_kinshasa|旗: 刚果（金）||flag
central_african_republic|旗: 中非共和国||flag
congo_brazzaville|旗: 刚果（布）||flag
switzerland|旗: 瑞士||flag
côte_d_ivoire|旗: 科特迪瓦||flag
cook_islands|旗: 库克群岛||flag
chile|旗: 智利||flag
cameroon|旗: 喀麦隆||flag
china|旗: 中国||
colombia|旗: 哥伦比亚||flag
clipperton_island|旗: 克利珀顿岛||flag
costa_rica|旗: 哥斯达黎加||flag
cuba|旗: 古巴||flag
cape_verde|旗: 佛得角||flag
curaçao|旗: 库拉索||flag
christmas_island|旗: 圣诞岛||flag
cyprus|旗: 塞浦路斯||flag
czechia|旗: 捷克||flag
germany|旗: 德国||
diego_garcia|旗: 迪戈加西亚岛||flag
djibouti|旗: 吉布提||flag
denmark|旗: 丹麦||flag
dominica|旗: 多米尼克||flag
dominican_republic|旗: 多米尼加共和国||flag
algeria|旗: 阿尔及利亚||flag
ceuta_melilla|旗: 休达及梅利利亚||flag
ecuador|旗: 厄瓜多尔||flag
estonia|旗: 爱沙尼亚||flag
egypt|旗: 埃及||flag
western_sahara|旗: 西撒哈拉||flag
eritrea|旗: 厄立特里亚||flag
spain|旗: 西班牙||
ethiopia|旗: 埃塞俄比亚||flag
european_union|旗: 欧盟||flag
finland|旗: 芬兰||flag
fiji|旗: 斐济||flag
falkland_islands|旗: 福克兰群岛||flag
micronesia|旗: 密克罗尼西亚||flag
faroe_islands|旗: 法罗群岛||flag
france|旗: 法国||
gabon|旗: 加蓬||flag
united_kingdom|旗: 英国||
grenada|旗: 格林纳达||flag
georgia|旗: 格鲁吉亚||flag
french_guiana|旗: 法属圭亚那||flag
guernsey|旗: 根西岛||flag
ghana|旗: 加纳||flag
gibraltar|旗: 直布罗陀||flag
greenland|旗: 格陵兰||flag
gambia|旗: 冈比亚||flag
guinea|旗: 几内亚||flag
guadeloupe|旗: 瓜德罗普||flag
equatorial_guinea|旗: 赤道几内亚||flag
greece|旗: 希腊||flag
south_georgia_south_sandwich_islands|旗: 南乔治亚和南桑威奇群岛||flag
guatemala|旗: 危地马拉||flag
guam|旗: 关岛||flag
guinea_bissau|旗: 几内亚比绍||flag
guyana|旗: 圭亚那||flag
hong_kong_sar_china|旗: 中国香港特别行政区||flag
heard_mcdonald_islands|旗: 赫德岛和麦克唐纳群岛||flag
honduras|旗: 洪都拉斯||flag
croatia|旗: 克罗地亚||flag
haiti|旗: 海地||flag
hungary|旗: 匈牙利||flag
canary_islands|旗: 加纳利群岛||flag
indonesia|旗: 印度尼西亚||flag
ireland|旗: 爱尔兰||flag
israel|旗: 以色列||flag
isle_of_man|旗: 马恩岛||flag
india|旗: 印度||flag
british_indian_ocean_territory|旗: 英属印度洋领地||flag
iraq|旗: 伊拉克||flag
iran|旗: 伊朗||flag
iceland|旗: 冰岛||flag
italy|旗: 意大利||
jersey|旗: 泽西岛||flag
jamaica|旗: 牙买加||flag
jordan|旗: 约旦||flag
japan|旗: 日本||
kenya|旗: 肯尼亚||flag
kyrgyzstan|旗: 吉尔吉斯斯坦||flag
cambodia|旗: 柬埔寨||flag
kiribati|旗: 基里巴斯||flag
comoros|旗: 科摩罗||flag
st_kitts_nevis|旗: 圣基茨和尼维斯||flag
north_korea|旗: 朝鲜||flag
south_korea|旗: 韩国||
kuwait|旗: 科威特||flag
cayman_islands|旗: 开曼群岛||flag
kazakhstan|旗: 哈萨克斯坦||flag
laos|旗: 老挝||flag
lebanon|旗: 黎巴嫩||flag
st_lucia|旗: 圣卢西亚||flag
liechtenstein|旗: 列支敦士登||flag
sri_lanka|旗: 斯里兰卡||flag
liberia|旗: 利比里亚||flag
lesotho|旗: 莱索托||flag
lithuania|旗: 立陶宛||flag
luxembourg|旗: 卢森堡||flag
latvia|旗: 拉脱维亚||flag
libya|旗: 利比亚||flag
morocco|旗: 摩洛哥||flag
monaco|旗: 摩纳哥||flag
moldova|旗: 摩尔多瓦||flag
montenegro|旗: 黑山||flag
st_martin|旗: 法属圣马丁||flag
madagascar|旗: 马达加斯加||flag
marshall_islands|旗: 马绍尔群岛||flag
north_macedonia|旗: 北马其顿||flag
mali|旗: 马里||flag
myanmar_burma|旗: 缅甸||flag
mongolia|旗: 蒙古||flag
macao_sar_china|旗: 中国澳门特别行政区||flag
northern_mariana_islands|旗: 北马里亚纳群岛||flag
martinique|旗: 马提尼克||flag
mauritania|旗: 毛里塔尼亚||flag
montserrat|旗: 蒙特塞拉特||flag
malta|旗: 马耳他||flag
mauritius|旗: 毛里求斯||flag
maldives|旗: 马尔代夫||flag
malawi|旗: 马拉维||flag
mexico|旗: 墨西哥||flag
malaysia|旗: 马来西亚||flag
mozambique|旗: 莫桑比克||flag
namibia|旗: 纳米比亚||flag
new_caledonia|旗: 新喀里多尼亚||flag
niger|旗: 尼日尔||flag
norfolk_island|旗: 诺福克岛||flag
nigeria|旗: 尼日利亚||flag
nicaragua|旗: 尼加拉瓜||flag
netherlands|旗: 荷兰||flag
norway|旗: 挪威||flag
nepal|旗: 尼泊尔||flag
nauru|旗: 瑙鲁||flag
niue|旗: 纽埃||flag
new_zealand|旗: 新西兰||flag
oman|旗: 阿曼||flag
panama|旗: 巴拿马||flag
peru|旗: 秘鲁||flag
french_polynesia|旗: 法属波利尼西亚||flag
papua_new_guinea|旗: 巴布亚新几内亚||flag
philippines|旗: 菲律宾||flag
pakistan|旗: 巴基斯坦||flag
poland|旗: 波兰||flag
st_pierre_miquelon|旗: 圣皮埃尔和密克隆群岛||flag
pitcairn_islands|旗: 皮特凯恩群岛||flag
puerto_rico|旗: 波多黎各||flag
palestinian_territories|旗: 巴勒斯坦领土||flag
portugal|旗: 葡萄牙||flag
palau|旗: 帕劳||flag
paraguay|旗: 巴拉圭||flag
qatar|旗: 卡塔尔||flag
reunion|旗: 留尼汪||flag union
romania|旗: 罗马尼亚||flag
serbia|旗: 塞尔维亚||flag
russia|旗: 俄罗斯||
rwanda|旗: 卢旺达||flag
saudi_arabia|旗: 沙特阿拉伯||flag
solomon_islands|旗: 所罗门群岛||flag
seychelles|旗: 塞舌尔||flag
sudan|旗: 苏丹||flag
sweden|旗: 瑞典||flag
singapore|旗: 新加坡||flag
st_helena|旗: 圣赫勒拿||flag
slovenia|旗: 斯洛文尼亚||flag
svalbard_jan_mayen|旗: 斯瓦尔巴和扬马延||flag
slovakia|旗: 斯洛伐克||flag
sierra_leone|旗: 塞拉利昂||flag
san_marino|旗: 圣马力诺||flag
senegal|旗: 塞内加尔||flag
somalia|旗: 索马里||flag
suriname|旗: 苏里南||flag
south_sudan|旗: 南苏丹||flag
sao_tome_principe|旗: 圣多美和普林西比||flag tom pr ncipe
el_salvador|旗: 萨尔瓦多||flag
sint_maarten|旗: 荷属圣马丁||flag
syria|旗: 叙利亚||flag
eswatini|旗: 斯威士兰||flag
tristan_da_cunha|旗: 特里斯坦-达库尼亚群岛||flag
turks_caicos_islands|旗: 特克斯和凯科斯群岛||flag
chad|旗: 乍得||flag
french_southern_territories|旗: 法属南部领地||flag
togo|旗: 多哥||flag
thailand|旗: 泰国||flag
tajikistan|旗: 塔吉克斯坦||flag
tokelau|旗: 托克劳||flag
timor_leste|旗: 东帝汶||flag
turkmenistan|旗: 土库曼斯坦||flag
tunisia|旗: 突尼斯||flag
tonga|旗: 汤加||flag
türkiye|旗: 土耳其||
trinidad_tobago|旗: 特立尼达和多巴哥||flag
tuvalu|旗: 图瓦卢||flag
taiwan|旗: 台湾||flag
tanzania|旗: 坦桑尼亚||flag
ukraine|旗: 乌克兰||flag
uganda|旗: 乌干达||flag
us_outlying_islands|旗: 美国本土外小岛屿||flag
united_nations|旗: 联合国||flag
united_states|旗: 美国||
uruguay|旗: 乌拉圭||flag
uzbekistan|旗: 乌兹别克斯坦||flag
vatican_city|旗: 梵蒂冈||flag
st_vincent_grenadines|旗: 圣文森特和格林纳丁斯||flag
venezuela|旗: 委内瑞拉||flag
british_virgin_islands|旗: 英属维尔京群岛||flag
us_virgin_islands|旗: 美属维尔京群岛||flag
vietnam|旗: 越南||flag
vanuatu|旗: 瓦努阿图||flag
wallis_futuna|旗: 瓦利斯和富图纳||flag
samoa|旗: 萨摩亚||flag
kosovo|旗: 科索沃||flag
yemen|旗: 也门||flag
mayotte|旗: 马约特||flag
south_africa|旗: 南非||flag
zambia|旗: 赞比亚||flag
zimbabwe|旗: 津巴布韦||flag
england|旗: 英格兰||flag
scotland|旗: 苏格兰||flag
wales|旗: 威尔士||flag
''';
