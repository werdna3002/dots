#!/usr/bin/env fish

/home/andy/.local/bin/vibepanel &

while true
    /home/andy/.local/bin/vibepanel bar hide >/dev/null 2>&1

    if test $status -eq 0
        break
    end

    sleep 1
end
