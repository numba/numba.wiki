#/bin/bash
if [ -z $1 ] ; then
    echo "usage: get_minutes.sh URL"
    exit 1
else
    echo "Will now dowload and rename file..."
    wget "$1/download"
    FILENAME="Minutes_$(head -1 download | cut -f4 -d' ' | sed s/-/_/g).md"
    mv -v download $FILENAME
    echo "... done. Now check the file and add to the Meeting-Minutes.md"
fi
