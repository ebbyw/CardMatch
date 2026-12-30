using System.Collections;
using System.Collections.Generic;
using UnityEngine;
using System;

public class BoardGenerator 
{
    internal const string CardTypes = "A23456789XJQK*";

    //numSpaces MUST BE EVEN
    public static char[] CreateBoard(int numSpaces){
     var uniqueCards = numSpaces/2;
     if(uniqueCards > CardTypes.Length) {
         Debug.LogError("Board Size is larger than number of available card types");
         return null;
     }

     var deck = new char[numSpaces];
     for(int i = 0, j=0 ; i < deck.Length; i+=2){
         deck[i] = CardTypes[j];
         deck[i+1] = CardTypes [j];
         j++;
     }
     
     var rng = new System.Random();
     rng.Shuffle(deck);

     return deck;

 }
}
