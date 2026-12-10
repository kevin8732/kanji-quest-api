-- 给文章加一个"外部音频地址"字段：管理员对已经拥有合法音频版权/授权的文章，
-- 可以直接填一个可公开访问的音频 URL，前台播放器优先用它，不用非得靠站内 AI 朗读。
ALTER TABLE en_articles ADD COLUMN audio_url TEXT;
