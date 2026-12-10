-- 再次修正"困难"档口语句子：上一版（0012）虽然口语化了，但内容偏叙事/一次性场景
-- （漏水龙头、并购谈判、徒步缺水等），不算真正的高频表达；这版换成表达观点/让步/假设/
-- 比较/建议这类日常反复会用到的功能性句型，语法难度不降但更贴近"高频"
-- 本地：npx wrangler d1 execute kanji-quest-db --local  --file=migrations/0013_speak_hard_tier_v3.sql
-- 远程：npx wrangler d1 execute kanji-quest-db --remote --file=migrations/0013_speak_hard_tier_v3.sql

DELETE FROM en_sentences WHERE mode = 'speak' AND difficulty = '困难';

INSERT INTO en_sentences (sentence, meaning_cn, phonetic, difficulty, category, mode, has_audio) VALUES
('I''d rather eat at home than go out, mainly because it''s healthier and a lot cheaper.', '我宁愿在家吃饭也不愿出去，主要是因为更健康而且便宜很多。', '/aɪd ˈræðər iːt æt hoʊm ðæn ɡoʊ aʊt ˈmeɪnli bɪˈkɔːz ɪts ˈhelθiər ənd ə lɑːt ˈtʃiːpər/', '困难', 'Daily Life', 'speak', 0),
('The more I think about it, the more I feel like we should just stay in tonight.', '我越想越觉得我们今晚应该就待在家里。', '/ðə mɔːr aɪ θɪŋk əˈbaʊt ɪt ðə mɔːr aɪ fiːl laɪk wiː ʃʊd dʒʌst steɪ ɪn təˈnaɪt/', '困难', 'Daily Life', 'speak', 0),
('If I''d known it was going to rain, I would''ve brought an umbrella.', '要是我知道会下雨，我就带伞了。', '/ɪf aɪd noʊn ɪt wəz ˈɡoʊɪŋ tə reɪn aɪ ˈwʊdəv brɔːt ən ʌmˈbrelə/', '困难', 'Daily Life', 'speak', 0),
('I used to hate mornings, but now I actually kind of enjoy getting up early.', '我以前很讨厌早起，但现在其实还挺喜欢早起的。', '/aɪ juːst tə heɪt ˈmɔːrnɪŋz bʌt naʊ aɪ ˈæktʃuəli kaɪnd əv ɪnˈdʒɔɪ ˈɡetɪŋ ʌp ˈɜːrli/', '困难', 'Daily Life', 'speak', 0),
('Even though I was exhausted, I still forced myself to go for a run.', '虽然很累，我还是逼自己去跑了个步。', '/ˈiːvən ðoʊ aɪ wəz ɪɡˈzɔːstəd aɪ stɪl fɔːrst maɪˈself tə ɡoʊ fər ə rʌn/', '困难', 'Daily Life', 'speak', 0),
('If I were you, I''d wait until we have more data before making a decision.', '如果我是你，我会等有更多数据了再做决定。', '/ɪf aɪ wər juː aɪd weɪt ənˈtɪl wiː hæv mɔːr ˈdeɪtə bɪˈfɔːr ˈmeɪkɪŋ ə dɪˈsɪʒən/', '困难', 'Business', 'speak', 0),
('The way I see it, we basically have two options: cut costs or raise prices.', '依我看，我们基本上有两个选择：削减成本或者涨价。', '/ðə weɪ aɪ siː ɪt wiː ˈbeɪsɪkli hæv tuː ˈɑːpʃənz kʌt kɔːsts ɔːr reɪz ˈpraɪsɪz/', '困难', 'Business', 'speak', 0),
('As far as I know, the deal hasn''t been finalized yet.', '据我所知，这笔交易还没敲定。', '/æz fɑːr æz aɪ noʊ ðə diːl ˈhæzənt bɪn ˈfaɪnəlaɪzd jet/', '困难', 'Business', 'speak', 0),
('We''re not entirely sure why sales dropped, but we have a few theories.', '我们也不太确定销售下滑的原因，但有几种猜测。', '/wɪər nɑːt ɪnˈtaɪərli ʃʊr waɪ seɪlz drɑːpt bʌt wiː hæv ə fjuː ˈθɪəriz/', '困难', 'Business', 'speak', 0),
('It might be worth reconsidering our approach given how things have changed.', '鉴于情况变化，也许值得重新考虑一下我们的方案。', '/ɪt maɪt biː wɜːrθ ˌriːkənˈsɪdərɪŋ ˈaʊər əˈproʊtʃ ˈɡɪvən haʊ θɪŋz həv tʃeɪndʒd/', '困难', 'Business', 'speak', 0),
('I''d definitely recommend booking in advance, especially during peak season.', '我强烈建议提前预订，尤其是在旺季。', '/aɪd ˈdefənətli ˌrekəˈmend ˈbʊkɪŋ ɪn ədˈvæns ɪˈspeʃəli ˈdʊrɪŋ piːk ˈsiːzən/', '困难', 'Travel', 'speak', 0),
('We ended up changing our plans at the last minute because of the weather.', '我们因为天气原因，最后临时改了计划。', '/wiː ˈendəd ʌp ˈtʃeɪndʒɪŋ ˈaʊər plænz æt ðə læst ˈmɪnɪt bɪˈkɔːz əv ðə ˈweðər/', '困难', 'Travel', 'speak', 0),
('It''s not as expensive as people think, as long as you plan ahead.', '其实没有大家想的那么贵，只要提前规划就行。', '/ɪts nɑːt æz ɪkˈspensɪv æz ˈpiːpəl θɪŋk æz lɔːŋ æz juː plæn əˈhed/', '困难', 'Travel', 'speak', 0),
('I wish we''d had more time to explore instead of rushing from place to place.', '真希望我们当时能有更多时间去探索，而不是从一个地方赶到另一个地方。', '/aɪ wɪʃ wiːd hæd mɔːr taɪm tə ɪkˈsplɔːr ɪnˈsted əv ˈrʌʃɪŋ frəm pleɪs tə pleɪs/', '困难', 'Travel', 'speak', 0),
('Compared to last time, the city felt a lot more crowded.', '跟上次比，这座城市感觉拥挤多了。', '/kəmˈperd tə læst taɪm ðə ˈsɪti felt ə lɑːt mɔːr ˈkraʊdəd/', '困难', 'Travel', 'speak', 0),
('I''m not entirely convinced by the argument, but I can see where it''s coming from.', '我不是完全被这个论点说服，但我能理解它的出发点。', '/aɪm nɑːt ɪnˈtaɪərli kənˈvɪnst baɪ ðə ˈɑːrɡjumənt bʌt aɪ kæn siː wer ɪts ˈkʌmɪŋ frʌm/', '困难', 'Academic', 'speak', 0),
('It depends on how you define success, to be honest.', '老实说，这取决于你怎么定义"成功"。', '/ɪt dɪˈpendz ɑːn haʊ juː dɪˈfaɪn səkˈses tə biː ˈɑːnəst/', '困难', 'Academic', 'speak', 0),
('There''s a good chance the results would look different with a bigger sample.', '样本更大的话，结果很可能会不一样。', '/ðerz ə ɡʊd tʃæns ðə rɪˈzʌlts wʊd lʊk ˈdɪfərənt wɪð ə ˈbɪɡər ˈsæmpəl/', '困难', 'Academic', 'speak', 0),
('I think it''s fair to say the theory has some merit, even if it''s not perfect.', '我觉得可以说这个理论有一定道理，即使并不完美。', '/aɪ θɪŋk ɪts fer tə seɪ ðə ˈθɪəri həz sʌm ˈmerɪt ˈiːvən ɪf ɪts nɑːt ˈpɜːrfɪkt/', '困难', 'Academic', 'speak', 0),
('The more research I do, the more questions I seem to have.', '我做的研究越多，好像问题就越多。', '/ðə mɔːr ˈriːsɜːrtʃ aɪ duː ðə mɔːr ˈkwestʃənz aɪ siːm tə hæv/', '困难', 'Academic', 'speak', 0);
