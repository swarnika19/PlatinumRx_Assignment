def remove_duplicates(text):
    seen = ""
    for ch in text:
        if ch not in seen:
            seen += ch
    return seen

print(remove_duplicates("programming"))
print(remove_duplicates("hello world"))