extends Area3D

var npc_dialogue

func _ready():

	npc_dialogue = [
		{
			"text": "This game needs to be defined better.",
			"choices": null
		},
		{
			"text": "I don't know what the game is about.",
			"choices": null
		},
		{
			"text": "So I made a GitHub and prayed",
			"choices": [
				{ "text": "What is GitHub?", "next": 4 },
				{ "text": "So true", "next": 3 }
			]
		},
		{
			"text": "Yeah.",
			"next": -1 ,
			"choices": null
		},
		{
			"text": "I would assume you know what GitHub is",
			"choices": null
		},
		{
			"text": "How else would you have found this.",
			"choices": null
		}
	]



func finished_talking(paramater):

	npc_dialogue = [
		{
			"text": "This game needs to be defined better.",
			"choices": null
		},
		{
			"text": "I don't know what the game is about.",
			"choices": null
		},
		{
			"text": "So I made a GitHub and prayed",
			"choices": [
				{ "text": "What is GitHub?", "next": 4 },
				{ "text": "So true", "next": 3 }
			]
		},
		{
			"text": "Yeah.",
			"next": -1 ,
			"choices": null
		},
		{
			"text": "I would assume you know what GitHub is",
			"choices": null
		},
		{
			"text": "How else would you have found this.",
			"choices": null
		}
	]
