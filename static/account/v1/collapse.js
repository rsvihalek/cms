function switchElement($element) {
    var x = document.getElementById($element);
    if ((x.style.display === "none") || (x.style.display === "")) {
        x.style.display = "block";
    } else {
        x.style.display = "none";
    }
    return false;
}
