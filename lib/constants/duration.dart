class durationWord {
  static String getDurationWord(Duration? duration) {
    String durationWord = duration == null
        ? ''
        : duration.inDays > 0
            ? duration.inDays.toString() + ' Day ago'
            : duration.inHours > 0
                ? duration.inHours.toString() + ' Hour ago'
                : duration.inMinutes > 0
                    ? duration.inMinutes.toString() + ' Minut ago'
                    : duration.inSeconds.toString() + ' Second ago';
    return durationWord;
  }
}
