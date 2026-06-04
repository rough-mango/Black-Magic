import queue
import tempfile
import threading
import numpy as np
import sounddevice as sd
from scipy.io.wavfile import write
from faster_whisper import WhisperModel
import time
import threading

FOLLOWUP_TIMEOUT = 8

followup_mode = False
last_command_time = 0

rumortype = ''

def followup_watcher():
    global followup_mode, last_command_time

    while True:
        time.sleep(0.5)

        if followup_mode and time.time() - last_command_time > FOLLOWUP_TIMEOUT:
            followup_mode = False
            print("...!?")
            with open('C:\\Program Files (x86)\\Steam\\steamapps\\common\\Barotrauma\\LocalMods\\BlackMagic\\INCOMING.txt', 'w') as f:
                print('/', file=f)

model = WhisperModel(
    "base",
    device="cpu",   
    compute_type="int8"
)

SAMPLE_RATE = 16000
CHUNK_SECONDS = 1.5

audio_queue = queue.Queue()

def audio_callback(indata, frames, time, status):
    if status:
        print(status)
    audio_queue.put(indata.copy())

def transcribe_worker():
    global followup_mode, last_command_time, rumortype
    threading.Thread(target=followup_watcher, daemon=True).start()
    buffer = []

    while True:
        audio = audio_queue.get()
        buffer.append(audio)

        duration = sum(len(x) for x in buffer) / SAMPLE_RATE

        if duration >= CHUNK_SECONDS:
            audio_data = np.concatenate(buffer, axis=0)

            with tempfile.NamedTemporaryFile(
                suffix=".wav",
                delete=False
            ) as tmp:
                write(
                    tmp.name,
                    SAMPLE_RATE,
                    (audio_data * 32767).astype(np.int16)
                )

                segments, _ = model.transcribe(
                    tmp.name,
                    language="en",
                    vad_filter=True,
                    initial_prompt="""
                    Common phrases:
                    heard rumour
                    """
                )

                text = " ".join(segment.text for segment in segments).strip()

                text = text.strip().lower()

                if not text:
                    buffer = []
                    continue
                
                if followup_mode and (
                    "rumour" not in text and "rumor" not in text
                ):
                    if "hot" in text or "harsh" in text or "heart" in text or "hurt" in text:
                        print("...that you felt hot")
                        rumortype = 'hot'
                        followup_mode = False
                    if "sick" in text:
                        print("...that you felt sick")
                        rumortype = 'sick'
                        followup_mode = False
                    if "away" in text:
                        print("...that you were flung away")
                        rumortype = 'flung'
                        followup_mode = False
                    if "asleep" in text:
                        print("...that you felt asleep")
                        rumortype = 'asleep'
                        followup_mode = False
                    if "mad" in text or "med" in text or "went" in text:
                        print("...that you went mad")
                        rumortype = 'mad'
                        followup_mode = False
                    last_command_time = time.time()

                if not followup_mode and (
                    "rumour" in text or "rumor" in text
                ):
                    followup_mode = True
                    last_command_time = time.time()
                    print("I heard a rumour..." + " " + text)

                with open('C:\\Program Files (x86)\\Steam\\steamapps\\common\\Barotrauma\\LocalMods\\BlackMagic\\INCOMING.txt', 'w') as f:
                    send = ''
                    if followup_mode == True:
                        send += 'rumor/'
                    else:
                        send += '/'
                    send += rumortype
                    rumortype = ''
                    print(send, file=f)
                
                print(text)
                    

            buffer = []

print("Listening... Press Ctrl+C to stop.")

threading.Thread(
    target=transcribe_worker,
    daemon=True
).start()

with sd.InputStream(
    samplerate=SAMPLE_RATE,
    channels=1,
    dtype="float32",
    callback=audio_callback
):
    while True:
        sd.sleep(1000)