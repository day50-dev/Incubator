<p align="center">
  <img src=https://github.com/user-attachments/assets/22298671-aa0d-48c6-b7da-35c169f89636>
  <br/>
  <strong>Early-stage Hackable HCI tools</strong>
</p>

An AI-first, privacy respecting, integrated diagnostic and development suite built the Unix way, through small tools that can be orchestrated together.

 * **Tmux Talkers**: Rebranded as [sidechat](https://github.com/day50-dev/sidechat)
 * **[Shell Snoopers](#the-shell-snoopers)**: Tiny tools for shining up your shell
 * **[Xorg Xtractors](#the-xorg-xtractors)**: LLM interception and injection in your Xorg

## zsh-llm

This is a convenience wrapper for using [`llcat`](https://github.com/day50-dev/simple-llm-cli) statefully. You can source it and it will expose the following functions:

  * `change-key`: Set the default file path for where the key is to be used
  * `change-model`: Same but for the model
  * `change-server`: Same but for the server (`base_url` in OpenAI parlance)
  * `change-timeout`: How long to wait for the response.
  * `llm`: a convenient one-shot way of using llcat
  * `llc`: a conversation wrapper version with streamdown
    
An installer is included: `install-zshllm.sh`

## The Shell Snoopers 

**shell-hook, shellwrap and wtf**

### Shell-hook.zsh

Moved to [Zummoner](https://github.com/day50-dev/Zummoner).

### Shellwrap

Moved to [ESChatch](https://github.com/day50-dev/ESChatch).

### fix-json.zsh

A zle widget that repairs broken JSON right on your command line, so that `curl -d '{name: "bob", tags: [a, b,]'` becomes valid before you hit enter. Put your cursor anywhere inside the quoted JSON and press `^Xj`. 

It finds the surrounding quotes (preferring the `'` shell wrapper, falling back to `"`, and running to end-of-line if you forgot the closing quote), sends the inside through [jsonrepair](https://github.com/josdejong/jsonrepair), and swaps the result back in with the quotes intact.

```bash
npm i -g jsonrepair
source fix-json.zsh
```

### Tabchat

This is a fairly simple script you can just add to your `.{shell}sh`:
```bash
function tabchat() {
    bt html $(bt active | cut -d ' ' -f 1) | markitdown | llm "Here is a document I'm going to ask you about" | sd
    llm chat -c | sd
}
```

This uses [brotab](https://github.com/balta2ar/brotab) to get the html from the  active tab (bt html) and then uses [markitdown](https://github.com/microsoft/markitdown) to convert it into ingestable markdown for an llm, then it uses [simonw's llm](https://github.com/simonw/llm) to add it to a context window and [streamdown](https://github.com/day50-dev/Streamdown) to format the markdowne.
![tabchat](https://github.com/user-attachments/assets/db5b1960-f0c3-4796-b9c5-fb5650fd859c)

### WTF
A tool designed to read a directory of files, describe their content, categorize their purposes and answer basic questions. Example!

(Notice how it has no idea what shellwrap does. Told you it was new! ;-) )

![un](https://github.com/user-attachments/assets/0fe52d11-cf79-45e1-ba3c-4bbbfba81610)

## The Xorg Xtractors

**kb-capture.py and llm-magic**

`kb-capture.py` captures keyboard events from an X server and converts them into a string.  It exits and prints the captured string when a semicolon (`;`) or colon (`:`) is pressed. `llm-magic` is a shell script that uses `kb-capture.py` to capture keyboard input, sends it to an LLM for processing, and displays the LLM's response using `dzen2` and then types it out using xdotool. 

Their powers combined gives you llm prompting in any application. Here the user is

 * ssh'ing to a remote machine
 * using a classic text editor (scite)
 * using classic vim

I do a keystroke to invoke `llm-magic`, type my request, then ; and it replaces my query with the response. Totally magic. Just like it says. 

![out](https://github.com/user-attachments/assets/07ed72d0-87ef-4270-b880-ae8797bd8c4e)


Thanks for stopping by!
