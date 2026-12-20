Contact
=======

You can write us with questions and suggestions.

.. raw:: html

   <form id="contact-form" class="contact-form" action="https://formsubmit.co/r.hijmans@gmail.com" method="POST">
     <input type="text" name="_honey" style="display:none" tabindex="-1" autocomplete="off">
     <input type="hidden" name="_subject" value="Carob website message">
     <input type="hidden" name="_template" value="table">
     <input type="hidden" name="_next" value="https://carob-data.org/contact.html?sent=1">
     <div class="form-group">
       <label for="contact-name">Name</label>
       <input class="form-control" id="contact-name" name="name" type="text" required autocomplete="name">
     </div>
     <div class="form-group">
       <label for="contact-email">Email</label>
       <input class="form-control" id="contact-email" name="email" type="email" required autocomplete="email">
     </div>
     <div class="form-group">
       <label for="contact-message">Message</label>
       <textarea class="form-control" id="contact-message" name="message" rows="6" required></textarea>
     </div>
     <button class="btn btn-primary" type="submit">Send</button>
     <p id="contact-status" class="mt-3" role="status"></p>
   </form>
   <script>
     if (new URLSearchParams(window.location.search).get("sent") === "1") {
       document.getElementById("contact-status").textContent = "Message sent. Thank you.";
       if (window.history && window.history.replaceState) {
         window.history.replaceState(null, "", window.location.pathname);
       }
     }
   </script>
