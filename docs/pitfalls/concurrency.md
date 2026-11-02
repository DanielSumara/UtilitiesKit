# Concurrency pitfalls

- An `AsyncStream` thrown away unused (`_ = clock.timeChanges()`) ends at once, so a test fake that counts held streams drops it: keep a second live stream in a variable and use it later
