// Begin Step: count down the tiny stop, or let the clock run.
if (state == "play") {
    if (freeze > 0) freeze -= 1; else time += 1;
}
