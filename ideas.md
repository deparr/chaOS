# chaOS
- lots of little mini games you need to manage at the same time
- once you lose all the games the game ends
- global score
- 5ish games - should be very simple, but time/focus constrained constrained games

- [x] need to be able to display windows over a background
- [x] windows need to be able to stack
- [x] they do not need to be resizable => toggle `resizable` flag
    - ehh keep them resizable but always set a reasonable minimum
      size
- [x] get input and sounds from different windows
- [x] should windows need to be focused to take input => Maybe, probably not
- [ ] can windows focus themselves, bringing themselves up to the top ???
    - yes, lost game windows should randomly get focused by the game manager, in a random position

- [ ] if you manage to get a high enough score, go to a 'you win'
  screen of an excel screenshot 
    - you get todays password which allows you work
    - if you don't, you get a 'you're fired' screen cause you weren't
      able to do your work that day

- [ ] games don't update the global score until they gameover
    - maybe, but then you don't know if you can stop
    - probably just always display score and then send a 'notif'
      when you unlock todays password

### games
- press the button
    - press the button when it flashes randomly or else you lose
    - only have 20s cumulative time to press snooze the alarm

- jump over the moving fence
    - periodically need to jump over a moving fence
    - one of the more consistent games

- stack boxes
    - stack boxes that accumulate over time
        - if your tower falls over or you accumulate too many unused boxes, you lose
        - timeout on box placement?
    
- catch falling blocks
  - shares controls with breakout

- 4 colored boxes. randomly hides them and asks which box was in which
  spot

- wind up toy / hmm maybe
    - doesn't score very well

- very slow moving breakout
    - lmao
 
