# [reword](https://shreykz.itch.io/reword)

[web playable demo link](https://shreykz.itch.io/reword)
<img width="1152" height="648" alt="Screenshot from 2026-12-23 12-19-54" src="https://github.com/user-attachments/assets/d1f50d4f-90c0-430e-8489-69d3c9f3f9ac" />


**project description**

reword is AI powered language translation with 70+ languages support. its built using GoDot game engine, thus fast. it uses the [Groq API]() to fetch translated content in a structured json format, that prevents excessive checks. just open it on [web]() > choose languages you want to translate from / to > hit load translation button (bottom right)

**tech stack**

here's list of technologies i used to build reword translator:
* [Groq's Inference](https://groq.com/) : groq is a fast inference provider. since I wanted reword fast, i used this.
* GoDot 4: godot is a popular and open source game engine! its also very lightweight.
* [itch.io](): to deploy this as a working demo.
* OpenAI gpt-oss-120b

**how to set it up yourself?**

* have Godot installed already
* git clone [https://github.com/shreykz/reword](https://github.com/shreykz/reword)
* open `cd reword` in godot and click "run"
note: you must paste your own groq api key in a separate `secrets.gd` file. get it from their official site dashboard.

**AI disclosure**

| category | ai declaration |
| --- | --- |
| assets / art | no |
| gdscript (code) | parts of the game's source code uses AI generated code |
