A file system turns a disk's numbered blocks into named files and folders.

## Inodes (Unix)

Each file has an **inode**: a record with everything about the file **except its name**:

- type, permissions, owner, size, timestamps;
- the number of **hard links** to it;
- pointers to the data blocks (direct pointers, then single, double and triple **indirect** blocks for big files).

A **directory** is just a special file listing *name to inode number* pairs.

## Hard links and symbolic links

| | Hard link | Symbolic link |
|---|---|---|
| What it is | another name for the same inode | a small file holding a path |
| `ls -li` | same inode number | different inode, shows `->` |
| Delete the original name | still works (the inode lives while links > 0) | broken (points at nothing) |
| Across file systems / to folders | no | yes |

Try it:

~~~
echo hi > a.txt
ln a.txt hard.txt
ln -s a.txt soft.txt
ls -li
rm a.txt
cat hard.txt soft.txt
~~~

## Allocation methods

- **Contiguous**: each file in one run of blocks. Fast, but fragments and files can't grow easily.
- **Linked**: each block points to the next (FAT is a variant with the pointers kept in a table).
- **Indexed**: an index block lists the data blocks (Unix inodes).

## Journaling

Writing a file updates several places (data, inode, free-space map). A crash in the middle can leave them inconsistent. A **journaling** file system (ext4, which your Bazzite PC may use, or btrfs) writes what it's about to do to a log first, so after a crash it can finish or undo the change.

## Check yourself

1. Where is a file's name stored: in its inode or somewhere else?
2. After `rm a.txt`, why does `hard.txt` still work but `soft.txt` doesn't?
3. What problem does journaling solve?
