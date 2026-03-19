obfuscated_000 = "w\x00\x7f\x00{\x00z\x00{\x00z\x00z\x00|\x00\xa7\x00v\x00\xa7\x00\xa7\x00y\x00\xab\x00v\x00~\x00~\x00}\x00~\x00~\x00\xa8\x00{\x00\xac\x00x\x00\xaa\x00}\x00~\x00{\x00\xa7\x00z\x00\xac\x00x\x00y\x00z\x00{\x00\xa8\x00\xaa\x00\x00\x00"
obfuscated_001 = "vwzwx"
obfuscated_002 = "\xaa\x00v\x00{\x00\x7f\x00z\x00{\x00}\x00~\x00y\x00\xab\x00\xaa\x00\xac\x00w\x00\x7f\x00\xac\x00\xa8\x00\xab\x00\x7f\x00\xa7\x00\xab\x00w\x00\xa9\x00\x00\x00"

obfuscated_string = obfuscated_000 + obfuscated_001 + obfuscated_002

def ceaser_cipher_decrypt_by_70(obfuscated_str):
    decrypted_chars = []
    for char in obfuscated_str:
        if char == '\x00':
            decrypted_chars.append(char)
        else:
            decrypted_char = chr((ord(char) - 70) % 256)
            decrypted_chars.append(decrypted_char)
    return ''.join(decrypted_chars)

if __name__ == "__main__":
    decrypted_string = ceaser_cipher_decrypt_by_70(obfuscated_string)
    print("Decrypted String:", decrypted_string)