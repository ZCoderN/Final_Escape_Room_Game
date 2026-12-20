#characters, images, sound effects and variables

define y = Character("[player_name]")
define g = Character("Ghost")
define r = Character("Receptionist")
define o = Character("Operator")

image bg outside = "outsidethebuilding01.png"
image bg inside = "insidethebuilding01.png"
image bg room = "room01.png"
image bg mirrorghost = "mirrorghost01.png"
# ghost images
image g_surprised = "ghostsurprised01.png"
image g_talk = "ghosttalk01.png"
image g_uncomfortable = "ghostuncomfortable01.png"
image g_creepy = "ghostcreepy01.png"
image g_amused = "ghostamused01.png"

#closeups
image bg signed = "papercutscene01.png"
image bg mic = "miccloseup01.png"
image bg box1 = "boxes01.png"
image bg box2 = "boxes02.png"
image bg box3 = "boxes03.png"

#sounds and music
define audio.fullmelody = "audio/fullmelody.mp3"
define audio.background = "audio/melodybackground.mp3"
define audio.door = "audio/door.mp3"
define audio.distorted = "audio/distorted.mp3"
define audio.attention = "audio/attention.mp3"

#variablessss
default ghost_relationship = 0

default scissors = False
default magnet = False
default key = False

default scissors_moment_reached = False
default magnet_moment_reached = False

default godot_window_checked = False
default godot_carpet_checked = False
default seen_camera = False

default ending = ""
default both_connected = False

init python:
    import json
    import os
    import time

    CONNECTION_FILE = os.path.join(
    os.path.expanduser("~"),
    "Downloads",
    "connection.json"
    )
    renpy.log("Connection file: {}".format(CONNECTION_FILE))

    LOCK_FILE = CONNECTION_FILE + ".lock"

    def read_connection():

        default_data = {
            "visual_novel": False,
            "point_and_click": False,
            "scissors_unlocked": False,
            "magnet_unlocked": False
        }

        try:
            with open(CONNECTION_FILE, "r", encoding="utf-8") as file:
                return json.load(file)

        except (IOError, ValueError):
            return default_data


    def update_connection(variable, value):
        data = read_connection()
        data["visual_novel"] = bool(data.get("visual_novel", False))
        data["point_and_click"] = bool(data.get("point_and_click", False))
        data[variable] = bool(value)
        if not data["visual_novel"] and not data["point_and_click"]:
            reset_variables = [
                "scissors_unlocked",
                "magnet_unlocked",
                "window_checked",
                "carpet_checked",
                "old_room",
                "goodbye_reached",
                "bad_ending_reached",
                "bad_route_active"
            ]
            for key in reset_variables:
                data[key] = False
        temp_file = CONNECTION_FILE + ".tmp"
        try:
            with open(temp_file, "w", encoding="utf-8") as file:
                json.dump(data, file, indent=4)
            os.replace(temp_file, CONNECTION_FILE)
            return True
        except Exception as error:
            renpy.log("Connection error: {}".format(error))
            return False

    def refresh_connection_status():
        data = read_connection()
        renpy.store.both_connected = (
            data.get("visual_novel", False)
            and data.get("point_and_click", False)
        )
        renpy.store.godot_window_checked = data.get(
            "window_checked", False
        )
        renpy.store.godot_carpet_checked = data.get(
            "carpet_checked", False
        )
        refresh_item_inventory()

    def refresh_item_inventory():
        data = read_connection()
        renpy.store.both_connected = (
            data.get("visual_novel", False)
            and data.get("point_and_click", False)
        )
        renpy.store.scissors = (
            renpy.store.both_connected
            and data.get("scissors_unlocked", False)
        )
        renpy.store.magnet = (
            renpy.store.both_connected
            and data.get("magnet_unlocked", False)
        )

    def publish_unlocked_items():
        if renpy.store.scissors_moment_reached:
            update_connection("scissors_unlocked", True)
        if renpy.store.magnet_moment_reached:
            update_connection("magnet_unlocked", True)

    def mark_visual_novel_off():
        update_connection("visual_novel", False)


    config.quit_callbacks.append(mark_visual_novel_off)
    config.overlay_screens.append("connection_indicator")



label start:

    # Scene 1
    scene bg outside
    play music audio.background fadein 2.0
    "Wow, I’ve seen this place online…"
    "But it feels different seeing it in person!"
    "This escape room business has been here for ages, even before the war."
    "I’ve been waiting for this the whole week, my first escape room!"

    # Scene 2
    scene bg inside
    "Hello!"
    r "Hello. What brings you here today?"
    "I made an online reservation…"
    $ player_name = renpy.input("What is your name?")
    $ player_name = player_name.strip()
    
    if player_name == "":
        $ player_name = "Y/N"
    r "[player_name], yes?"
    y "How did you know?"
    r "That was the first one-person escape room booking we’ve had in a long time."
    r "And it seems like you came here alone. Am I correct?"
    "Ouch."
    y "Um, yes."
    r "Perfect. Just sign here, and we are ready to go."
    scene bg signed
    y "Signed!"
    scene bg inside
    r "Go down that corridor and turn left. Your room is at the end."
    y "Got it, thank you!"
    r "Have fun!"
    y "You too-thanks!"

    # Scene 3
    scene bg room
    y "Woah!"
    y "Okay…"
    y "Two hours… I can do it!"
    play sound audio.door
    o "Welcome to the escape room!"
    o "Today I’m going to be helpi-"
    scene bg mic
    play sound audio.distorted
    o "..."
    scene bg room
    y "...?"
    o "Did… oh… Bad conne-"
    y "Is the microphone broken?"
    y "..."
    y "Oh, what if it was planned?"
    y "Maybe it’s part of the game!"
    y "I should take a look around."

    # Scene 4
    scene bg room
    $ seen_calendar = False
    $ seen_chair = False
    $ seen_boxes = False
    label investigate_menu:
        $ refresh_connection_status()
        if seen_calendar and seen_chair and seen_boxes:
            jump ghost_intro
        menu:
            "Look around the room:"

            "Calendar" if not seen_calendar:
                $ seen_calendar = True

                y "Hmm..."
                y "Year XC-28, that was around 60 years ago..."
                y "I wonder if it's accurate."
                y "One day is circled in red."
                y "16 February..."

                jump investigate_menu

            "Rocking Chair" if not seen_chair:
                $ seen_chair = True

                y "Looks vintage in a way."
                y "Definitely good quality."
                y "I don't see any clues on it for now."
                y "Might just be a decoration..."

                jump investigate_menu

            "Boxes" if not seen_boxes:
                $ seen_boxes = True

                y "Three boxes. Something must be inside..."
                scene bg box1
                y "Hmm, I can only move the one on top."
                y "Inside..."
                scene bg box2
                y "A pair of scissors?"
                y "That must be important!"
                scene bg mic
                play sound audio.distorted
                pause 1.0
                scene bg box3
                y "I will keep them for now."
                $ scissors_moment_reached = True
                if both_connected:
                    $ update_connection("scissors_unlocked", True)
                $ refresh_item_inventory()
                pause 0.5
                scene bg room
                jump investigate_menu

            "Camera" if (
                both_connected
                and godot_window_checked
                and godot_carpet_checked
                and not seen_camera
            ):
                $ seen_camera = True
                y "The camera… seems to be turned off?"
                y "Could that really be a part of the game?"
                y "..."
                jump investigate_menu

    label ghost_intro:
    # Scene 5
    scene bg room
    y "Okay, so..."
    y "I've checked the calendar, boxes, and the rocking chair."
    y "I'm not sure where this is going."
    y "There must be something…"
    y "What else can I-"
    scene bg mirrorghost
    y "!?"
    y "...Special effects? The tickets weren't THAT expensive."
    scene bg room
    g "Special effects? You’ve got your hopes up."
    show g_creepy
    with dissolve
    y "..."
    hide g_creepy
    show g_surprised
    g "..."
    y "How… how did you get here?"
    hide g_surprised
    show g_talk
    g "I’ve been here since the very beginning."
    hide g_talk
    show g_surprised
    y "I didn’t see you."
    hide g_surprised
    show g_talk
    g "No, I didn’t wish to be seen."
    hide g_talk
    show g_surprised
    y "Are you a… cosplayer?"
    hide g_surprised
    show g_uncomfortable
    g "..."
    hide g_uncomfortable
    show g_talk
    g "I’m not going to comment on that."
    hide g_talk
    show g_surprised
    y "I’m not crazy, right?"
    hide g_surprised
    show g_talk
    g "I hope so."
    g "Either way, you aren’t progressing much here."
    hide g_talk
    show g_creepy
    g "(Good…)"
    hide g_creepy
    show g_surprised
    y "What was that?"
    hide g_surprised
    show g_talk
    g "Nothing."
    hide g_talk
    show g_surprised
    menu:
        "Introduce yourself":
            $ ghost_relationship += 1
            y "My name is [player_name]."
            y "Came here to try out the escape room."
            y "I've never been to one before..."
            "*The ghost nodes.*"
            y "..."

        "Act sceptical":
            $ ghost_relationship -= 1
            y "This was supposed to be a one-person escape room."
            y "And yet you are here."
            hide g_surprised
            show g_talk
            g "Does that displease you?"
            hide g_talk
            show g_surprised
            y "That's not what I paid for."
            hide g_surprised
            show g_talk
            g "Not surprised. I don't think you have any friends."
            hide g_talk
            show g_surprised

    menu:
        "Ask how she is doing":
            $ ghost_relationship += 1
            y "How are you?"
            hide g_surprised
            show g_talk
            g "How am I doing?"
            hide g_talk
            show g_amused
            g "You're an interesting one..."
            hide g_amused
            show g_talk
            g "I'm okay though... I think."
            hide g_talk
            show g_surprised
            y "*That's a bit awkard*"

        "Ask about the escape room":
            $ ghost_relationship -= 1
            y "You seem familiar with this room."
            hide g_surprised
            show g_talk
            g "You could say that."
            hide g_talk
            show g_surprised
            y "Do you know how to get out of here?"
            g "..."
            y "You won't tell me?"
            "*The ghost shakes her head.*"

    # Scene 6
    scene bg room
    hide g_surprised
    show g_talk
    g "I’ve been here for so long."
    hide g_talk
    show g_surprised
    y "How long?"
    hide g_surprised
    show g_talk
    g "Care to hear my story?"
    menu:
            "Yes.":
                $ ghost_relationship += 1
                g "That was before the war."
                hide g_talk
                show g_surprised
                y "You mean the war in XC-47?"
                hide g_surprised
                show g_talk
                g "Precisely."
                g "This place had a different owner. Still an escape room business."
                g "I came here after school."
                g "Alone. Just like you did."
                g "I was so excited for this…"
                g "I wouldn’t be if I knew how it would end."
                hide g_talk
                show g_uncomfortable
                g "The war broke out. I was in the escape room."
                g "I wasn’t the only one in the building, no."
                g "But I was the only one who missed the evacuation."
                $ update_connection("old_room", True)
                g "I was crouched under a table when they were checking the cameras."
                y "!"
                g "I stayed here."
                g "Of course, I tried to finish the escape room."
                g "I had all the time in the world for that."
                hide g_uncomfortable
                show g_talk
                g "But the door wouldn’t open…"
                g "For days."
                y "..."
                g "And that’s it. I’m so sick of this place already."
                hide g_talk
                show g_surprised
                y "You can’t leave, can you?"
                hide g_surprised
                show g_talk
                g "If I could, I wouldn’t be here now."
                hide g_talk
                show g_surprised
                y "Makes sense."
                hide g_surprised
                show g_talk
                g "But. That’s in the past now."
                g "It’s just the first time that I get to share my story."
                hide g_talk
                show g_surprised
                y "Thank you for telling me…?"
                y "*Should I be saying that?*"
                hide g_surprised
                show g_amused
                g "You remind me of myself in the past… a bit."
    
            "Not really.":
                $ ghost_relationship -= 1
                hide g_talk
                show g_surprised
                y "I only have 2 hours."
                y "Well. probably less now."
                g "..."
                y "..."
                "*The ghost shakes her head.*"
                hide g_surprised
                show g_talk
                g "Spend your time wisely, then."
                hide g_talk
                "*The ghost vanishes?*"
                y "What? Where did you…?"
    

    # Scene 6
    scene bg room
    if ghost_relationship > 0:
        show g_surprised
        y "...I’m not sure what to do."
        hide g_surprised
        show g_talk
        g "It’s not that obvious."
        g "But it’s doable, and I’ve had ages to master all the puzzles."
        hide g_talk
    else:
        $ update_connection("bad_route_active", True)
        y "...I’m not sure what to do."
        g "It’s not that obvious."
        g "Good luck, [player_name]."
    
    # Scene 7
    scene bg room
    $ rechecked_calendar = False
    $ rechecked_chair = False
    label recheck_menu:
        menu:
            "Look around the room:"
    
            "Calendar" if not rechecked_calendar:
                $ rechecked_calendar = True
                if ghost_relationship > 0:
                    show g_talk
                    g "See that calendar?"
                    hide g_talk
                    show g_surprised
                    y "Yeah...?"
                    hide g_surprised
                    show g_talk
                    g "The marked day, 16 February."
                    hide g_talk
                    show g_surprised
                    y "I had a feeling it was important."
                    hide g_surprised
                    show g_talk
                    g "The other side of the room, you need to put the number in the safe."
                    hide g_talk
                    show g_surprised
                    y "It isn’t 1602, no."
                    hide g_surprised
                    show g_talk
                    g "On the other side of the room, the photo with the books, red, black, red, black…"
                    hide g_talk
                    show g_surprised
                    y "We need to interchange the numbers?"
                    hide g_surprised
                    show g_talk
                    g "Precisely!"
                    hide g_talk
                    show g_surprised
                    y "1062 worked!"
                    hide g_surprised
                    show g_talk
                    g "Open it..."
                    hide g_talk
                    show g_surprised
                    y "..."
                    y "A key!"
                    hide g_surprised
                else:
                    y "16 February…"
                    y "It has to be important, it’s circled…"
                    y "...1602? 0216? But what do I do with that?"
                    y "..."
                    y "Ghost?"
                    g "Yeah?"
                    y "Can you help me?"
                    g "..."
                    y "Eh..."
    
                jump recheck_menu
    
            "Rocking Chair" if not rechecked_chair:
                $ rechecked_chair = True
                if ghost_relationship > 0:
                    show g_talk
                    g "I see you are looking at the rocking chair."
                    hide g_talk
                    show g_surprised
                    y "Mhm."
                    hide g_surprised
                    show g_talk
                    g "Sit on it."
                    hide g_talk
                    show g_surprised
                    y "Wait, really?"
                    hide g_surprised
                    show g_talk
                    g "Yes, just do it…"
                    hide g_talk
                    y "Okay…"
                    g "Now look at the mirror. Pay attention to what you see in it."
                    y "A wardrobe."
                    g "Yes. You need to open it."
                    y "!"
                    y "There is only a hat inside…"
                    g "You have the scissors, right?"
                    y "Mhm...?"
                    g "Cut the hat, trust me."
                    y "Like…"
                    g "In half."
                    y "..."
                    y "!"
                    y "There is a... magnet? Inside."
                    $ magnet_moment_reached = True
                    if both_connected:
                        $ update_connection("magnet_unlocked", True)
                    $ refresh_item_inventory()
                    show g_talk
                    g "Precisely."
                    hide g_talk

                else:
                    y "Why is it here?"
                    y "Decoration feels a little wrong, there aren’t many things here."
                    y "Okay…"
                    y "Hey, ghost!"
                    g "What do you want…?"
                    y "What’s with the chair?"
                    g "Don’t know… Sit on it?"
                    y "HA HA. Sure…"
                    y "Eh, I’m not going to solve this…"
    
                if rechecked_calendar and rechecked_chair:
                    jump pre_ending

                jump recheck_menu
label pre_ending:
    if ghost_relationship > 0:
        jump good_ending
    else:
        jump bad_ending

label good_ending:
        scene bg room
        show g_talk
        g "Now, Put the magnet to the microphone."
        g "After you do that, you will be able to use the key on the door."
        hide g_talk
        y "We did it!"
        g "Yeah..."
        y "But you can’t leave…"
        g "No..."
        g "For me to leave…"
        g "I would need to trap someone else in my place."
        g "I couldn’t do that to you…"
        y "..."
        y "I’m sorry, I wish there was a way to help you."
        y "I will keep looking, maybe I will find something."
        g "That’s… nice of you."
        g "Please don’t come back here again."
        y "..."
        g "Don’t make that sad face, just go please."
        y "Goodbye!"
        g "Goodbye, [player_name]!"
        $ update_connection("goodbye_reached", True)
        return

label bad_ending:
        scene bg room
        y "..."
        show g_creepy
        y "Why aren’t you saying anything?"
        g "There is nothing to say."
        g "For me to leave…"
        g "I would need to trap someone else in my place."
        g "And I might finally be free."
        y "S-surely someone will come for me, I booked it online."
        y "My reservation must be in the system."
        g "I told myself something similar, you know…"
        g "And then?"
        y "..."
        g "I died here, alone."
        g "I’m sorry, [player_name]."
        y "Noo, you aren’t serious!"
        g "The conditions for me to move on are met. You will stay here for days, just like I did."
        g "I can make it impossible for them to open this door."
        g "Goodbye, [player_name]!"
        y "No, please wait!"
        hide g_creepy
        y "No… I should have been nicer to her."
        $ update_connection("bad_ending_reached", True)
        return

label before_main_menu:

    $ update_connection("visual_novel", True)

    return

screen connection_indicator():

    timer 0.5 action Function(
        refresh_connection_status
    ) repeat True

    if both_connected:

        text "●":
            color "#35D68A"
            size 40
            xalign 0.03
            yalign 0.03